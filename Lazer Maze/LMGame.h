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

@interface LMGame : NSObject

- (NSSet *)allObjects;

@property (strong, nonatomic) NSSet *walls;
@property (strong, nonatomic) NSSet *lazers;
@property (strong, nonatomic) NSSet *mirrors;

@property (strong, nonatomic) LMObject *selectedObject;

- (void)destroyObject:(LMObject *)object;

@end
