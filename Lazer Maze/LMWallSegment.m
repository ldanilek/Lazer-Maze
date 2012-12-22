//
//  LMWallSegment.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMWallSegment.h"

@implementation LMWallSegment

@synthesize orientation=_orientation, color=_color;

- (void)setColor:(LMColor)color {
    if (color==ColorWhite) {
        _color=color;
    }
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation) {
        _orientation=orientation;
    }
}

- (double)reflectingAngle {
    if (self.orientation==OrientationBottom||self.orientation==OrientationTop) {
        return 0;
    } else {
        return M_PI/2;
    }
}

@end
