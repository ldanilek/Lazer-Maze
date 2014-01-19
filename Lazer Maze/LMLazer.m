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
    self.activations++;
}

- (BOOL)isOn {
    return self.activations!=0;
}

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorBlue||color==ColorYellow||color==ColorOrange||color==ColorGreen) {
        super.color=color;
    }
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation||OrientationTopLeft==orientation||OrientationTopRight==orientation||OrientationBottomLeft==orientation||OrientationBottomRight==orientation) {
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
    if (orientation==OrientationBottomLeft) {
        self.angle=3*M_PI/4;
    }
    if (orientation==OrientationBottomRight) {
        self.angle=M_PI/4;
    }
    if (orientation==OrientationTopLeft) {
        self.angle=5*M_PI/4;
    }
    if (orientation==OrientationTopRight) {
        self.angle=7*M_PI/4;
    }
}

- (void)turnOff {
    self.activations--;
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
            self.activations=1;
        }
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    LMLazer *lazer = [[self.class alloc] initWithLocationX:self.location.horizontalIndex y:self.location.verticalIndex atOrientation:self.orientation withColor:self.color];
    lazer.angle=self.angle;
    lazer.beam=self.beam;
    lazer.objectTouched=self.objectTouched;
    lazer.activations=self.activations;
    return lazer;
}

- (NSString *)description {
    return [super.description stringByAppendingFormat:@" on:%d", self.isOn];
}

@end
