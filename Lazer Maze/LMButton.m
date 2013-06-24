//
//  LMButton.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/1/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMButton.h"

@implementation LMButton

- (BOOL)absorbtionDoesSomething {
    return YES;
}

- (double)reflectingAngle {
    if (self.orientation==OrientationBottom||self.orientation==OrientationTop) {
        return 0;
    } else {
        return M_PI/2;
    }
}

- (void)setActivated:(BOOL)activated {
    if (activated!=_activated) {
        _activated=activated;
        if (activated) {
            for (LMObject <LMLinkableObject> * object in self.linkedObjects) {
                [object turnOn];
            }
        } else {
            for (LMObject <LMLinkableObject> * object in self.linkedObjects) {
                [object turnOff];
            }
        }
    }
}

- (void)touchWithBeamOfColor:(LMColor)color {
    
}

@end
