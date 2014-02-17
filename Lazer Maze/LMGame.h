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

#define NOTIFICATION_CHALLENGE_CHANGED @"Note: the challenge status has changed"

#import "LMLevel.h"

//Main Model Object
@interface LMGame : NSObject <NSCopying, NSCoding>

//designated initializer is init

- (BOOL)gameComplete;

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

@property (nonatomic) BOOL challengeActive;
- (void)resetChallenge;
- (NSString *)challenge;

@property (strong, nonatomic) LMObject <LMSelectableObject> *selectedObject;
//send these through game so it automatically checks if game is over
- (void)changeAngleTo:(double)angle;
- (void)changeAngleBy:(double)angle;
- (void)changePointTo:(CGPoint)centerPoint;
- (void)deselectObject:(LMObject <LMSelectableObject> *)obj;//called after a delay, so obj might not be selected

- (void)destroyObject:(LMObject *)object;
- (void)createObject:(LMObject *)object;

- (void)resetGame;

//moves doors, updates buttons and activated things.
//I am changing where these things take place so I can easily calculate where a superposition is occuring and stop instantly when the game is won.
- (void)update:(double)timestep;
- (void)updateDueToChanges;

@end

static BOOL isRightAngle(double angle) {
#define RIGHT_VARIANCE .01
    double cosine = ABS(cos(angle));
    return cosine<RIGHT_VARIANCE||(ABS(1-cosine)<RIGHT_VARIANCE);
}
