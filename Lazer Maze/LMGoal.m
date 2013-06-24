//
//  LMGoal.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMGoal.h"

@implementation LMGoal

- (BOOL)absorbtionDoesSomething {
    return YES;
}

- (void)setColor:(LMColor)color {
    if (color==ColorRed||color==ColorGreen||color==ColorOrange||color==ColorYellow||color==ColorBlue) {
        super.color=color;
    }
}

@end
