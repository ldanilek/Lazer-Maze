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
#define CHALLENGE_DONT_CROSS_BEAMS @"Don't cross the beams!"
#define CHALLENGE_FINISH_TOGETHER @"Activate all goals at the same time."

#define MAX_LEVEL 32
#define MAX_CLEAR_LEVEL 16

typedef enum {
    LMLevelClear,
    LMLevelFoggy,
} LMLevelType;

@interface LMLevel : NSObject

- (id)initWithLevel:(int)levelIndex type:(LMLevelType)type; //designated initializer

@property (nonatomic) int levelIndex;//starts at 1
@property (nonatomic) LMLevelType levelType;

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

+ (void)completeLevel:(int)level type:(LMLevelType)type challenge:(BOOL)challenge;
+ (BOOL)completedLevel:(int)level type:(LMLevelType)type;
+ (BOOL)completedChallengeForLevel:(int)level type:(LMLevelType)type;
+ (BOOL)resetAllLevels;
+ (BOOL)unlockAllLevels;
+ (void)downloadFromICloud;

+ (int)numberOfLevelsCompletedWithType:(LMLevelType)type;

@end
