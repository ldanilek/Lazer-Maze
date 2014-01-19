//
//  LMWallSegment.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMWallSegment.h"

@implementation LMWallSegment

- (void)setColor:(LMColor)color {
    //if (color==ColorLightGray||color==ColorDarkGray||color==ColorWhite) {
        super.color=color;
    //}
}

- (void)setOrientation:(LMOrientation)orientation {
    if (orientation==OrientationBottom||orientation==OrientationTop||OrientationLeft==orientation||OrientationRight==orientation||OrientationDiagonalBottomToTop==orientation||OrientationDiagonalTopToBottom==orientation) {
        super.orientation=orientation;
    }
}

- (double)reflectingAngle {
    if (self.orientation==OrientationDiagonalTopToBottom) {
        return M_PI/4;
    }
    if (self.orientation==OrientationDiagonalBottomToTop) {
        return M_PI*3/4;
    }
    if (self.orientation==OrientationBottom||self.orientation==OrientationTop) {
        return 0;
    } else {
        return M_PI/2;
    }
}

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation {
    if (self=[self init]) {
        LMLocation location;
        location.horizontalIndex=x;
        location.verticalIndex=y;
        self.location=location;
        self.orientation=orientation;
        self.color=ColorLightGray;
    }
    return self;
}

@end
