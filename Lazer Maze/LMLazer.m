//
//  LMLazer.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMLazer.h"

@implementation LMLazer

- (void)turnOn {
    self.on=YES;
}

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorBlue||color==ColorYellow||color==ColorOrange||color==ColorGreen) {
        super.color=color;
    }
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation) {
        super.orientation=orientation;
    }
    if (orientation==OrientationRight) {
        self.angle=0;
    }
    if (orientation==OrientationLeft) {
        self.angle=M_PI;
    }
    if (orientation==OrientationUp) {
        self.angle = 3*M_PI/2;
    }
    if (orientation==OrientationDown) {
        self.angle=M_PI/2;
    }
}

- (void)turnOff {
    self.on=NO;
}

- (void)setAngle:(double)angle {
    while (angle>2*M_PI) {
        angle-=2*M_PI;
    }
    while (angle<0) {
        angle+=2*M_PI;
    }
    _angle=roundAngle(angle);
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation withColor:(LMColor)color {
    if (self=[super initWithLocationX:x y:y atOrientation:orientation withColor:color]) {
        if (self.color==ColorRed) {
            self.on=YES;
        }
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    LMLazer *lazer = [[self.class alloc] initWithLocationX:self.location.horizontalIndex y:self.location.verticalIndex atOrientation:self.orientation withColor:self.color];
    lazer.angle=self.angle;
    lazer.beam=self.beam;
    lazer.objectTouched=self.objectTouched;
    lazer.on=self.isOn;
    return lazer;
}

@end
