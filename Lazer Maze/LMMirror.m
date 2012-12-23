//
//  LMMirror.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMMirror.h"

@implementation LMMirror

@synthesize orientation=_orientation;
- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationDiagonalBottomToTop||orientation==OrientationDiagonalTopToBottom) {
        _orientation=orientation;
    }
    if (self.orientation==OrientationDiagonalBottomToTop) {
        self.angle = 3*M_PI/4;
    }
    if (self.orientation==OrientationDiagonalTopToBottom) {
        self.angle = M_PI/4;
    }
}

- (double)reflectingAngle {
    return self.angle;
}

@end
