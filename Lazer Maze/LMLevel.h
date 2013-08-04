//
//  LMLevel.h
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

#define CHALLENGE_NONE @"No challenges"
#define CHALLENGE_DONT_USE_MIRRORS @"Solve the level without rotating or moving any mirrors."
#define CHALLENGE_DONT_ROTATE_MIRRORS @"Solve the level without rotating any mirrors."
#define CHALLENGE_RIGHT_ANGLES @"Solve level with all lazers at right angles"

#define MAX_LEVEL 20

@interface LMLevel : NSObject

- (id)initWithLevel:(int)levelIndex; //designated initializer

@property (nonatomic) int levelIndex;//starts at 1

//these are guaranteed to not change
- (NSString *)instruction;
- (CGRect)rectForInstruction;
- (NSString *)name;//level name

@property (strong, nonatomic, readonly) NSOrderedSet *walls;
@property (strong, nonatomic, readonly) NSOrderedSet *lazers;
@property (strong, nonatomic, readonly) NSOrderedSet *mirrors;
@property (nonatomic, strong, readonly) NSOrderedSet *buttons;
@property (nonatomic, strong, readonly) NSOrderedSet *goals;
@property (nonatomic, strong, readonly) NSOrderedSet *doors;

- (void)resetLevel;

- (NSString *)challenge;

//+ (int)lastUnlockedLevel;
+ (void)completeLevel:(int)level challenge:(BOOL)challenge;
+ (BOOL)completedLevel:(int)level;
+ (BOOL)completedChallengeForLevel:(int)level;
+ (BOOL)resetAllLevels;
+ (BOOL)unlockAllLevels;

@end
