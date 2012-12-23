//
//  LMView.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol InterpreterProtocol <NSObject>

- (UIColor *)colorForObject:(id)object;
- (UIBezierPath *)pathForObject:(id)object;

@end

@interface LMView : UIView

@property (strong, nonatomic) NSSet *objects;//displayable objects

@property (weak, nonatomic) IBOutlet id <InterpreterProtocol> interpreter;

@end
