//
//  LMOptions.h
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LMOptions : NSObject

+ (BOOL)grid;
+ (BOOL)setGrid:(BOOL)grid;
+ (BOOL)colorBlind;
+ (BOOL)setColorBlind:(BOOL)colorBlind;
+ (BOOL)resetProgress;
+ (BOOL)unlockLevels;
+ (BOOL)snapAngle;
+ (BOOL)setSnapAngle:(BOOL)snap;
+ (BOOL)halfRotating;

@end
