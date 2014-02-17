//
//  LMOptions.m
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMOptions.h"
#import "LMLevel.h"

#define GRID_KEY @"Storage key for grid boolean"
#define COLOR_BLIND_KEY @"Storage key for color blind boolean"
#define SNAP_ANGLE @"snap angle"

@implementation LMOptions

+ (BOOL)colorBlind {
    return [[NSUserDefaults standardUserDefaults] boolForKey:COLOR_BLIND_KEY];
}

+ (BOOL)setColorBlind:(BOOL)colorBlind {
    [[NSUserDefaults standardUserDefaults] setBool:colorBlind forKey:COLOR_BLIND_KEY];
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (BOOL)resetProgress {
    return [LMLevel resetAllLevels];
}

+ (BOOL)unlockLevels {
    return [LMLevel unlockAllLevels];
}

+ (BOOL)halfRotating {
    return NO;
}

@end
