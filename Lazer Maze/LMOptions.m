//
//  LMOptions.m
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMOptions.h"

#define GRID_KEY @"Storage key for grid boolean"

@implementation LMOptions

+ (BOOL)grid {
    return [[NSUserDefaults standardUserDefaults] boolForKey:GRID_KEY];
}

+ (void)setGrid:(BOOL)grid {
    [[NSUserDefaults standardUserDefaults] setBool:grid forKey:GRID_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
