//
//  LMOptions.h
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface LMOptions : NSObject

+ (BOOL)colorBlind;
+ (BOOL)setColorBlind:(BOOL)colorBlind;
+ (BOOL)resetProgress;
+ (BOOL)unlockLevels;

//quick rotate makes deselect after rotate immediate and makes the lazer always point towards the finger.
+ (BOOL)quickRotate;
+ (BOOL)setQuickRotate:(BOOL)quickRotate;

@end
