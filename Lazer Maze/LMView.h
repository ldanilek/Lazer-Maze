//
//  LMView.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol InterpreterProtocol <NSObject>

- (NSArray *)pathColors;
- (void)prepareForDrawing;

@end

@interface LMView : UIView

@property (weak, nonatomic) IBOutlet id <InterpreterProtocol> interpreter;

- (void)update;

@end