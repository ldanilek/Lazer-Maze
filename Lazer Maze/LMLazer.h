//
//  LMLazer.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMLazer : LMObject <LMSelectableObject, LMLinkableObject, NSCopying>

//like a cookie!
@property (nonatomic, strong) id beam;

@property (nonatomic) double angle;
@property (atomic, getter = isOn) BOOL on;

@property (nonatomic, weak) id objectTouched;//button or goal

@end
