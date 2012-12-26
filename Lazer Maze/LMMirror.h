//
//  LMMirror.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMMirror : LMObject <LMSelectableObject>

- (double)period;
@property (nonatomic) double angle;
@property (nonatomic) CGPoint centerPoint;

@end
