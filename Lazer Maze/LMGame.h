//
//  LMGame.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@class LMObject;
@protocol LMSelectableObject;

#import "LMLevel.h"

//Main Model Object
@interface LMGame : NSObject <NSCopying, NSCoding>

@property (strong, nonatomic) LMLevel *level;
@property (nonatomic) LMLevelType levelType;//set this before setting level index
@property (nonatomic) int levelIndex;

@property (strong, nonatomic) NSOrderedSet *allObjects;
@property (nonatomic, readonly) NSOrderedSet *selectableObjects;

@property (strong, nonatomic) NSOrderedSet *walls;
@property (strong, nonatomic) NSOrderedSet *lazers;
@property (strong, nonatomic) NSOrderedSet *mirrors;
@property (nonatomic, strong) NSOrderedSet *buttons;
@property (nonatomic, strong) NSOrderedSet *goals;
@property (nonatomic, strong) NSOrderedSet *doors;

- (NSString *)challenge;

@property (strong, nonatomic) LMObject <LMSelectableObject> *selectedObject;
- (void)changeAngleTo:(double)angle;

- (void)destroyObject:(LMObject *)object;
- (void)createObject:(LMObject *)object;

- (void)resetGame;

//moves doors, updates buttons and activated things.
//I am changing where these things take place so I can easily calculate where a superposition is occuring and stop instantly when the game is won.
- (void)update:(double)timestep;

@end
