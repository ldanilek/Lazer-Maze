//
//  LMLazer.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMLazer.h"

@implementation LMLazer

@synthesize color=_color, orientation=_orientation;

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorBlue||color==ColorYellow) {
        _color=color;
    }
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation) {
        _orientation=orientation;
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

@end
