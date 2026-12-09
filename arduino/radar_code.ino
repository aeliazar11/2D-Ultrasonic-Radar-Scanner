#include <Servo.h>

Servo radarServo;

const int trigPin = 10;
const int echoPin = 11;
const int buzzerPin = 8;

void setup() {
  radarServo.attach(9);
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);
  pinMode(buzzerPin, OUTPUT);
  Serial.begin(9600);
}

// Pings the HC-SR04 and returns distance in cm (0 if out of range)
float getDistance() {
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  long duration = pulseIn(echoPin, HIGH, 30000);  // 30 ms timeout
  if (duration == 0) {
    return 0;
  }
  return (duration * 0.0343) / 2;
}

// Handles proximity alert and Serial formatting for each angle
void scanAtAngle(int angle) {
  radarServo.write(angle);
  delay(30);  // Let the servo settle before pinging

  float distance = getDistance();

  // Trigger active buzzer if an object is within 20 cm
  if (distance > 0 && distance < 20) {
    digitalWrite(buzzerPin, HIGH);
  } else {
    digitalWrite(buzzerPin, LOW);
  }

  // Print clean CSV format for MATLAB: angle,distance
  Serial.print(angle);
  Serial.print(",");
  Serial.println(distance);
}

void loop() {
  // Sweep forward: 0 to 180 degrees
  for (int angle = 0; angle <= 180; angle += 2) {
    scanAtAngle(angle);
  }

  // Sweep backward: 180 down to 0 degrees
  for (int angle = 180; angle >= 0; angle -= 2) {
    scanAtAngle(angle);
  }
}