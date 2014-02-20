//
//  LMMirror.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"
#define NOTIFICATION_MIRROR_OVERLOADED @"A mirror just overloaded! the notification's object is the mirror that overloaded."

@interface LMMirror : LMObject <LMSelectableObject>

@property (nonatomic) double angle;
@property (nonatomic) CGPoint centerPoint;
- (void)overload:(double)superposition;

@property (nonatomic) double presence;//between 0-1. changes when overloaded. Represent with alpha component of color. when this reaches 0, remove from model.

@end
