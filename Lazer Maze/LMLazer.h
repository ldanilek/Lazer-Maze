//
//  LMLazer.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMLazer : LMObject <LMSelectableObject, LMLinkableObject>

- (double)period;//max angle
@property (nonatomic) double angle;
@property (nonatomic) CGPoint centerPoint;
- (void)turnOn;
@property (nonatomic) BOOL on;

@end
