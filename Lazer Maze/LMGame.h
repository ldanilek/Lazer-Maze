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

@class LMLevel;

#define LMSelectedObjectDidUpdateNotification @"Hey! The Selected Object has changed! Update stuff!"
//posted with LMGame as object

//Main Model Object
@interface LMGame : NSObject

@property (strong, nonatomic) LMLevel *level;
@property (nonatomic) int levelIndex;

@property (strong, nonatomic) NSOrderedSet *allObjects;
@property (nonatomic, readonly) NSOrderedSet *selectableObjects;

@property (strong, nonatomic) NSOrderedSet *walls;
@property (strong, nonatomic) NSOrderedSet *lazers;
@property (strong, nonatomic) NSOrderedSet *mirrors;
@property (nonatomic, strong) NSOrderedSet *buttons;
@property (nonatomic, strong) NSOrderedSet *goals;

@property (strong, nonatomic) LMObject <LMSelectableObject> *selectedObject;
- (void)changeAngleTo:(double)angle;

- (void)destroyObject:(LMObject *)object;
- (void)createObject:(LMObject *)object;

- (void)resetGame;

@end
