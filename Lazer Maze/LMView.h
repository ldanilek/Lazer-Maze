//
//  LMView.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol InterpreterProtocol <NSObject>

- (NSArray *)changingPathColors;
- (NSArray *)unchangingPathColors;
- (void)prepareForDrawing;
- (UIBezierPath *)strokedPathForIndex:(int)n; //only if changing (this is the crosshairs and the beams)
- (BOOL)gameIsOver;

@end

@interface LMView : UIView

@property (weak, nonatomic) IBOutlet id <InterpreterProtocol> interpreter;
@property (nonatomic) BOOL changing;

- (void)update;

@end