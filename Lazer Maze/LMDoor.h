//
//  LMDoor.h
//  Lazer Maze
//
//  Created by Lee Danilek on 6/26/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMDoor : LMObject <LMLinkableObject>

@property (nonatomic) double angle;
@property (nonatomic, readonly, getter = isOpen) BOOL open;

@property (nonatomic) LMOrientation closedOrientation;
@property (nonatomic) LMOrientation openOrientation;

- (void)open;
- (void)close;

- (LMOrientation)hinge;
- (LMOrientation)swingingCorner;

- (id)initWithLocationX:(unsigned int)x y:(unsigned int)y atOrientation:(LMOrientation)orientation openOrientation:(LMOrientation)open withColor:(LMColor)color;//designated initializer

@end
