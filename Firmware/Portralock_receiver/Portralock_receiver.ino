/*
  E-ink Keychain — USB image receiver
  Board:   RP2040-Zero (Arduino IDE: Earle Philhower core, "Waveshare RP2040 Zero")
  Display: GDEY0154D67 (200x200, SSD1681) via GxEPD2

  IMPORTANT (Arduino IDE): Tools -> Flash Size -> pick an option WITH a filesystem
  (e.g. "2MB (Sketch: 1984KB, FS: 64KB)"). Without FS, images still show
  but are not saved, and the device reports fs=0 to the web app.

  Serial protocol (USB CDC; baud rate is ignored, but never open at 1200 baud,
  that reboots the RP2040 into the bootloader):

    Host -> "PING"
    Dev  -> "EINK 1 200x200 fs=<0|1>\n"

    Host -> "IMG1" + 5000 bytes bitmap + 2 bytes CRC16 (big-endian)
            bitmap: 200x200, 1 bit/pixel, row-major, MSB = leftmost pixel, 1 = black
            CRC16-CCITT (poly 0x1021, init 0xFFFF) over the 5000 bitmap bytes
    Dev  -> "ACK\n"                    frame received, checksum OK, refreshing
            "OK saved\n" / "OK unsaved\n"   refresh done
         or "ERR crc\n" / "ERR timeout\n"
*/

#include <SPI.h>
#include <LittleFS.h>
#include <GxEPD2_BW.h>

// ---- Pins (board 2) ----
#define EPD_SCK   2
#define EPD_MOSI  3
#define EPD_CS    5
#define EPD_DC    6
#define EPD_RST   7
#define EPD_BUSY  8

// ---- Settings ----
static const uint8_t  ROTATION        = 2;      // 0..3, match how the screen sits in the case
static const bool     REDRAW_ON_BOOT  = true;   // redraw stored image on power-up
static const uint32_t RX_TIMEOUT_MS   = 3000;   // abort a half-received frame after this

// ---- Constants ----
static const uint16_t W = 200, H = 200;
static const size_t   IMG_BYTES = (size_t)W * H / 8;   // 5000
static const char*    IMG_PATH  = "/image.bin";
static const char*    TMP_PATH  = "/image.tmp";
static const uint32_t MAGIC_IMG  = ('I' << 24) | ('M' << 16) | ('G' << 8) | '1';
static const uint32_t MAGIC_PING = ('P' << 24) | ('I' << 16) | ('N' << 8) | 'G';

GxEPD2_BW<GxEPD2_154_GDEY0154D67, GxEPD2_154_GDEY0154D67::HEIGHT>
  display(GxEPD2_154_GDEY0154D67(EPD_CS, EPD_DC, EPD_RST, EPD_BUSY));

uint8_t  img[IMG_BYTES];
uint8_t  rxbuf[IMG_BYTES + 2];
size_t   rxlen = 0;
bool     receiving = false;
uint32_t magic = 0;
uint32_t lastByteMs = 0;
bool     fsOk = false;

uint16_t crc16(const uint8_t* d, size_t n) {
  uint16_t c = 0xFFFF;
  for (size_t i = 0; i < n; i++) {
    c ^= (uint16_t)d[i] << 8;
    for (uint8_t b = 0; b < 8; b++) c = (c & 0x8000) ? (c << 1) ^ 0x1021 : (c << 1);
  }
  return c;
}

void showImage(const uint8_t* bmp) {
  display.setRotation(ROTATION);
  display.setFullWindow();
  display.fillScreen(GxEPD_WHITE);
  display.drawBitmap(0, 0, bmp, W, H, GxEPD_BLACK);
  display.display(false);   // full refresh
  display.hibernate();
}

void showSplash() {
  display.setRotation(ROTATION);
  display.setFullWindow();
  display.fillScreen(GxEPD_WHITE);
  display.drawRect(4, 4, W - 8, H - 8, GxEPD_BLACK);
  display.setTextColor(GxEPD_BLACK);
  display.setTextSize(3);
  display.setCursor(28, 60);
  display.print("PLUG ME");
  display.setCursor(64, 95);
  display.print("IN!");
  display.setTextSize(1);
  display.setCursor(22, 150);
  display.print("Send your art over USB-C");
  display.display(false);
  display.hibernate();
}

bool loadImage() {
  if (!fsOk || !LittleFS.exists(IMG_PATH)) return false;
  File f = LittleFS.open(IMG_PATH, "r");
  if (!f) return false;
  bool ok = (f.size() == IMG_BYTES) && (f.read(img, IMG_BYTES) == IMG_BYTES);
  f.close();
  return ok;
}

bool saveImage() {
  if (!fsOk) return false;
  File f = LittleFS.open(TMP_PATH, "w");
  if (!f) return false;
  bool ok = (f.write(img, IMG_BYTES) == IMG_BYTES);
  f.close();
  if (!ok) return false;
  LittleFS.remove(IMG_PATH);
  return LittleFS.rename(TMP_PATH, IMG_PATH);
}

void handleFrame() {
  uint16_t got = ((uint16_t)rxbuf[IMG_BYTES] << 8) | rxbuf[IMG_BYTES + 1];
  if (crc16(rxbuf, IMG_BYTES) != got) {
    Serial.println("ERR crc");
    return;
  }
  memcpy(img, rxbuf, IMG_BYTES);
  Serial.println("ACK");
  Serial.flush();
  showImage(img);
  Serial.println(saveImage() ? "OK saved" : "OK unsaved");
}

void setup() {
  Serial.begin(115200);

  SPI.setSCK(EPD_SCK);
  SPI.setTX(EPD_MOSI);
  // 0 = no GxEPD2 debug output on Serial (it would confuse the web app)
  delay(1500);   // give the display/power time to settle before the boot draw
  display.init(0, true, 2, false);

  fsOk = LittleFS.begin();

  if (loadImage()) {
    if (REDRAW_ON_BOOT) showImage(img);
  } else {
    showSplash();
  }
}

void loop() {
  while (Serial.available() > 0) {
    uint8_t b = (uint8_t)Serial.read();
    lastByteMs = millis();

    if (!receiving) {
      magic = (magic << 8) | b;            // sliding 4-byte window, resyncs on garbage
      if (magic == MAGIC_IMG) {
        receiving = true;
        rxlen = 0;
      } else if (magic == MAGIC_PING) {
        Serial.print("EINK 1 200x200 fs=");
        Serial.println(fsOk ? 1 : 0);
        magic = 0;
      }
    } else {
      rxbuf[rxlen++] = b;
      if (rxlen == sizeof(rxbuf)) {
        handleFrame();
        receiving = false;
        magic = 0;
      }
    }
  }

  if (receiving && millis() - lastByteMs > RX_TIMEOUT_MS) {
    Serial.println("ERR timeout");
    receiving = false;
    magic = 0;
  }
}