//
//  LMLazer.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMLazer : LMObject <LMSelectableObject, LMLinkableObject>

//like a cookie!
@property (nonatomic, strong) id beam;

@property (nonatomic) double angle;
@property (nonatomic, getter = isOn) BOOL on;

@end
