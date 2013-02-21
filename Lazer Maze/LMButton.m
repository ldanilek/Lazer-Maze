//
//  LMButton.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/1/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMButton.h"

@implementation LMButton

- (double)reflectingAngle {
    if (self.orientation==OrientationBottom||self.orientation==OrientationTop) {
        return 0;
    } else {
        return M_PI/2;
    }
}

- (void)setDepressed:(BOOL)depressed {
    if (depressed!=_depressed) {
        _depressed=depressed;
        if (depressed) {
            for (LMObject <LMLinkableObject> * object in self.linkedObjects) {
                [object turnOn];
            }
        } else {
            for (LMObject <LMLinkableObject> * object in self.linkedObjects) {
                [object turnOff];
            }
        }
        [self changed];
    }
}

- (void)touchWithBeamOfColor:(LMColor)color {
    
}

@end
