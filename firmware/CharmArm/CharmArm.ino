#include <math.h>
#include <Servo.h>

#ifndef PRESTO_VISION
#define PRESTO_VISION 0
#endif
#if PRESTO_VISION
#include <Wire.h>
#include "HUSKYLENS.h"
HUSKYLENS camera;
bool cameraReady = false;
unsigned long nextVision = 0;

void readVision(unsigned long now) {
  if ((long)(now - nextVision) < 0) return;
  nextVision = now + (cameraReady ? 200 : 1500);
  Wire.beginTransmission(0x32);
  if (Wire.endTransmission() != 0) { cameraReady = false; return; }
  if (!cameraReady) cameraReady = camera.begin(Wire);
  if (!cameraReady || !camera.requestBlocks()) { cameraReady = false; return; }
  if (!camera.available()) return;
  HUSKYLENSResult block = camera.read();
  Serial.print(F("ID=")); Serial.print(block.ID);
  Serial.print(F(" x=")); Serial.print(block.xCenter);
  Serial.print(F(" y=")); Serial.println(block.yCenter);
}
#endif

const byte servoPins[] = {11, 12, 5, 3, 7, 8};
const byte knobPins[] = {A0, A1, A3, A2, A6, A7};
// Start small. Narrow a limit if a servo buzzes or a cable pulls tight.
const byte span[] = {32, 18, 18, 20, 20, 20};
const byte padSensePin = 9;
const byte savePin = 6;
const byte playPin = 4;
const byte capacity = 8;
const byte extensionEnable = 2;
byte axisCount = 4;
Servo motors[6];
byte angle[6] = {90, 90, 90, 90, 90, 90};
byte poses[capacity][6];
byte poseCount = 0;
byte poseIndex = 0;
bool playing = false;
bool centering = false;
unsigned long nextTick = 0;
unsigned long arrivedAt = 0;

struct Button {
  byte pin;
  bool raw;
  bool stable;
  unsigned long changedAt;
};
bool pressed(Button &button, unsigned long now);
Button saveButton = {savePin, HIGH, HIGH, 0};
Button playButton = {playPin, HIGH, HIGH, 0};

bool pressed(Button &button, unsigned long now) {
  bool sample = digitalRead(button.pin);
  if (sample != button.raw) {
    button.raw = sample;
    button.changedAt = now;
  }
  if (sample == button.stable || now - button.changedAt < 30) return false;
  button.stable = sample;
  return sample == LOW;
}

const int8_t stickDirection[] = {1,1,1};
const int8_t servoDirection[] = {-1,1,1,1};
const float radPerDeg = 0.01745329252f;
const float shoulderLength = 52.0f;
const float forwardOffset = 49.0f + 41.44f;
const float upwardOffset = 5.12f;
const float sideOffset = 21.8f;
const float shoulderHeight = 46.35f;
const float liftHome = 45.0f;
const float elbowHome = -60.0f;
const float stepMm = 0.42f;
bool waitForCenter=false;
bool pendingSave=false;
unsigned long downAt=0;
float targetX, targetY, targetZ, gripAngle;
int neutral[3];
bool sticksReady = false;
unsigned long neutralSince = 0;

void analogSample(byte axis) {
  analogRead(knobPins[axis]);
}

bool centerSticks(unsigned long now) {
  for (byte i=0; i<3; ++i) {
    analogSample(i);
    neutral[i]=analogRead(knobPins[i]);
    if (abs(neutral[i]-512)>105) { neutralSince=0; return false; }
  }
  if (!neutralSince) neutralSince=now;
  return now-neutralSince>=300;
}

float speedFor(byte axis) {
  analogSample(axis);
  int delta=(analogRead(knobPins[axis])-neutral[axis])*stickDirection[axis];
  int travel=abs(delta)-70;
  if (travel<=0) return 0;
  return (delta>0 ? 1 : -1)*(travel>442 ? 442 : travel)/442.0f;
}

void syncPosition() {
  float yaw=servoDirection[0]*(angle[0]-90)*radPerDeg;
  float lift=(liftHome+servoDirection[1]*(angle[1]-90))*radPerDeg;
  float fore=lift+(elbowHome+servoDirection[2]*(angle[2]-90))*radPerDeg;
  float reach=shoulderLength*cosf(lift)+forwardOffset*cosf(fore)-upwardOffset*sinf(fore);
  targetX=sideOffset*cosf(yaw)-reach*sinf(yaw);
  targetY=reach*cosf(yaw)+sideOffset*sinf(yaw);
  targetZ=shoulderHeight+shoulderLength*sinf(lift)+forwardOffset*sinf(fore)+upwardOffset*cosf(fore);
  gripAngle=angle[3];
}

bool tryMove(float x, float y, float z, byte *targets) {
  float r2=x*x+y*y-sideOffset*sideOffset;
  if (r2<=0 || y<=0) return false;
  float reach=sqrtf(r2);
  float h=z-shoulderHeight;
  float distal=sqrtf(forwardOffset*forwardOffset+upwardOffset*upwardOffset);
  float cosine=(r2+h*h-shoulderLength*shoulderLength-distal*distal)/(2*shoulderLength*distal);
  if (cosine<-1 || cosine>1) return false;
  float bend=-acosf(cosine);
  float lift=atan2f(h,reach)-atan2f(distal*sinf(bend),shoulderLength+distal*cosine);
  float delta[]={
    (atan2f(sideOffset,reach)-atan2f(x,y))/radPerDeg,
    lift/radPerDeg-liftHome,
    (bend-atan2f(upwardOffset,forwardOffset))/radPerDeg-elbowHome
  };
  for (byte i=0;i<3;i++) {
    if (fabsf(delta[i])>span[i]) return false;
  }
  for (byte i=0;i<3;i++) targets[i]=byte(90.5f+servoDirection[i]*delta[i]);
  targetX=x;
  targetY=y;
  targetZ=z;
  return true;
}

void manualMove(byte *targets) {
  float dx=speedFor(0), dy=speedFor(1);
  float dz=0;
  if (saveButton.raw!=saveButton.stable) {
    dx=dy=0;
  } else if (saveButton.stable==LOW) {
    if (dx || dy) pendingSave=false;
    dz=dy;
    dx=dy=0;
  } else if (waitForCenter) {
    if (!dx && !dy) waitForCenter=false;
    dx=dy=0;
  }
  float scale=stepMm/sqrtf(fmaxf(1,dx*dx+dy*dy));
  if (dx || dy || dz) {
    for (byte n=0;n<3;n++,scale*=0.5f) {
      if (tryMove(targetX+dx*scale,targetY+dy*scale,targetZ+dz*scale,targets)) break;
    }
  }
  gripAngle+=servoDirection[3]*speedFor(2)*0.85f;
  gripAngle=fmaxf(90-span[3],fminf(90+span[3],gripAngle));
  targets[3]=byte(gripAngle+0.5f);
}

void setup() {
#if PRESTO_VISION
  Serial.begin(115200);
  Wire.begin();
  Wire.setClock(100000);
  Wire.setWireTimeout(25000, true);
  camera.setTimeOutDuration(30);
#endif
  pinMode(extensionEnable, INPUT_PULLUP);
  pinMode(padSensePin, INPUT_PULLUP);
  pinMode(savePin, INPUT_PULLUP);
  pinMode(playPin, INPUT_PULLUP);
  pinMode(LED_BUILTIN, OUTPUT);
  delay(40);
  axisCount = digitalRead(extensionEnable) == LOW ? 6 : 4;
  centering = digitalRead(padSensePin) == LOW && digitalRead(savePin) == LOW && digitalRead(playPin) == LOW;
  digitalWrite(LED_BUILTIN, centering);
  for (byte i = 0; i < axisCount; ++i) {
    motors[i].attach(servoPins[i], 1000, 2000);
    motors[i].write(90);
  }
}

void loop() {
  if (centering) return;
  unsigned long now = millis();
#if PRESTO_VISION
  readVision(now);
#endif
  if (digitalRead(padSensePin) != LOW) {
    playing = false;
    sticksReady = false;
    pendingSave=false;
    waitForCenter=false;
    neutralSince = 0;
    arrivedAt = 0;
    digitalWrite(LED_BUILTIN, LOW);
    return;
  }
  if (!sticksReady) {
    if (digitalRead(savePin) == LOW || digitalRead(playPin) == LOW) {
      neutralSince = 0;
      return;
    }
    if (centerSticks(now)) {
      saveButton = {savePin, HIGH, HIGH, now};
      playButton = {playPin, HIGH, HIGH, now};
      nextTick = now;
      syncPosition();
      sticksReady = true;
    }
    return;
  }
  bool wasDown=saveButton.stable==LOW;
  if (pressed(saveButton, now)) {
    downAt=now;
    pendingSave=!playing && !speedFor(0) && !speedFor(1);
  }
  bool released=wasDown && saveButton.stable==HIGH;
  bool save=released && pendingSave && now-downAt<300 && !speedFor(0) && !speedFor(1);
  if (released) {
    waitForCenter=speedFor(0) || speedFor(1);
    pendingSave=false;
  }
  bool play = pressed(playButton, now);
  if (save && !playing && poseCount < capacity) {
    memcpy(poses[poseCount++], angle, sizeof(angle));
  }
  if (play && poseCount) {
    playing = !playing;
    pendingSave=false;
    if (!playing) syncPosition();
    poseIndex = 0;
    arrivedAt = 0;
    digitalWrite(LED_BUILTIN, playing);
  }
  if ((long)(now - nextTick) < 0) return;
  nextTick = now + 20;
  byte targets[4];
  memcpy(targets,angle,sizeof(targets));
  if (!playing) manualMove(targets);
  bool reached = true;
  for (byte i = 0; i < axisCount; ++i) {
    if (!playing && i>=4) analogSample(i);
    byte target = playing ? poses[poseIndex][i] : i<4 ? targets[i] :
        map(analogRead(knobPins[i]), 0, 1023, 90 - span[i], 90 + span[i]);
    if (angle[i] == target) continue;
    reached = false;
    angle[i] += angle[i] < target ? 1 : -1;
    motors[i].write(angle[i]);
  }
  if (!playing || !reached) {
    arrivedAt = 0;
    return;
  }
  if (!arrivedAt) arrivedAt = now;
  if (now - arrivedAt >= 500) {
    poseIndex = (poseIndex + 1) % poseCount;
    arrivedAt = 0;
  }
}
