//
//  LMMirror.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMMirror.h"

@implementation LMMirror

- (double)period {
    return M_PI;
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationDiagonalBottomToTop||orientation==OrientationDiagonalTopToBottom) {
        super.orientation=orientation;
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

- (void)setAngle:(double)angle {
    while (angle>M_PI) {
        angle-=M_PI;
    }
    while (angle<0) {
        angle+=M_PI;
    }
    _angle=roundAngle(angle);
    [self changed];
}

@end
