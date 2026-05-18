#include <Arduino.h>

// ピン定義
#define LED1_PIN 5
#define LED2_PIN 6
#define UART_RX_PIN 43

// UART設定
#define UART_BAUD_RATE 115200

// UARTインスタンス（ESP32-S3ではSerial1を使用）
HardwareSerial SerialUART(1);

// LED1点滅用の変数
unsigned long lastLED1Blink = 0;
bool led1State = false;
const unsigned long LED1_BLINK_INTERVAL = 500; // 500ms間隔

// LED2点滅用の変数
unsigned long lastLED2Blink = 0;
bool led2State = false;
const unsigned long LED2_BLINK_DURATION = 100; // 100ms点滅

void setup() {
  // USBシリアル初期化（デバッグ用）
  Serial.begin(115200);
  delay(1000);
  
  // LEDピンを出力に設定
  pinMode(LED1_PIN, OUTPUT);
  pinMode(LED2_PIN, OUTPUT);
  
  // 初期状態：LEDは消灯
  digitalWrite(LED1_PIN, LOW);
  digitalWrite(LED2_PIN, LOW);
  
  // UART初期化（RXのみ、TXは使用しない）
  SerialUART.begin(UART_BAUD_RATE, SERIAL_8N1, UART_RX_PIN, -1);
  
  Serial.println("UART受信システム開始");
  Serial.print("UART_RX: GPIO");
  Serial.println(UART_RX_PIN);
  Serial.print("ボーレート: ");
  Serial.println(UART_BAUD_RATE);
}

void loop() {
  unsigned long currentMillis = millis();
  
  // LED1の常時点滅処理
  if (currentMillis - lastLED1Blink >= LED1_BLINK_INTERVAL) {
    lastLED1Blink = currentMillis;
    led1State = !led1State;
    digitalWrite(LED1_PIN, led1State ? HIGH : LOW);
  }
  
  // UART受信処理
  if (SerialUART.available()) {
    // 受信データを読み取り、USBシリアルに出力
    while (SerialUART.available()) {
      char receivedChar = SerialUART.read();
      Serial.write(receivedChar);
    }
    
    // LED2を点滅（受信時）
    digitalWrite(LED2_PIN, HIGH);
    led2State = true;
    lastLED2Blink = currentMillis;
  }
  
  // LED2の点滅終了処理（指定時間後に消灯）
  if (led2State && (currentMillis - lastLED2Blink >= LED2_BLINK_DURATION)) {
    digitalWrite(LED2_PIN, LOW);
    led2State = false;
  }
}
