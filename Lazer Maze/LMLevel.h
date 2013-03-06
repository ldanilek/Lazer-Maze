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

@interface LMLevel : NSObject

- (id)initWithLevel:(int)levelIndex; //designated initializer

@property (nonatomic) int levelIndex;//starts at 1

@property (strong, nonatomic, readonly) NSOrderedSet *walls;
@property (strong, nonatomic, readonly) NSOrderedSet *lazers;
@property (strong, nonatomic, readonly) NSOrderedSet *mirrors;
@property (nonatomic, strong, readonly) NSOrderedSet *buttons;
@property (nonatomic, strong, readonly) NSOrderedSet *goals;

- (void)resetLevel;

- (NSString *)challenge;

@end
