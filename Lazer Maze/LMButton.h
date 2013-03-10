//
//  LMButton.h
//  Lazer Maze
//
//  Created by Lee Danilek on 1/1/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMObject.h"

@interface LMButton : LMObject

@property (nonatomic, strong) NSSet *linkedObjects; // must be LMObject <LMLinkableObject> *
@property (nonatomic, getter = isDepressed) BOOL depressed;

@end