//
//  LMGame.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

//Main Model Object
#import "LMObject.h"
#import "LMWallSegment.h"
#import "LMLazer.h"
#import "LMMirror.h"

#define LMSelectedObjectDidUpdateNotification @"Hey! The Selected Object has changed! Update stuff!"
//posted with LMGame as object

@interface LMGame : NSObject

@property (strong, nonatomic) NSOrderedSet *allObjects;

@property (strong, nonatomic) NSOrderedSet *walls;
@property (strong, nonatomic) NSOrderedSet *lazers;
@property (strong, nonatomic) NSOrderedSet *mirrors;

@property (strong, nonatomic) LMObject <LMSelectableObject> *selectedObject;
- (void)changeAngleTo:(double)angle;

- (void)destroyObject:(LMObject *)object;
- (void)createObject:(LMObject *)object;

@end
