//
//  LMView.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMView.h"

@interface LMView ()

@end

@implementation LMView

- (BOOL)isChanging {
    return self.type==DisplaySelected||self.type==DisplayChanging||self.type==DisplayHighlights;
}

- (id)initWithFrame:(CGRect)frame type:(ViewType)type interpreter:(id<InterpreterProtocol>)interpreter {
    if (self = [super initWithFrame:frame]) {
        self.type = type;
        self.backgroundColor=[UIColor clearColor];
        self.interpreter=interpreter;
        self.userInteractionEnabled=NO;
    }
    return self;
}

- (void)update {
    if (![self.interpreter gameIsOver]) {
        if (self.changing) {
            [self setNeedsDisplay];
        } else {
            if (!self.hasDrawn) {
                [self setNeedsDisplay];
            } else {
                NSLog(@"don't update");
            }
        }
    }
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    NSArray *pathColors = [self.interpreter pathColorsForView:self];
    NSArray *paths = pathColors[0];
    NSArray *colors = pathColors[1];
    for (int n=0; n<paths.count; n++) {
        UIColor *color = colors[n];
        if (self.type==DisplayHighlights) {
            CGContextSetShadowWithColor(context, CGSizeZero, 3, [color CGColor]);
        }
        UIBezierPath *path = paths[n];
        [color set];
        [path fill];
        //[path stroke];
        
        UIBezierPath *strokePath = [self.interpreter strokedPathForView:self index:n];
        [strokePath stroke];
    }
    
    pathColors = [self.interpreter strokedPathColorsForView:self];
    paths = pathColors[0];
    colors = pathColors[1];
    for (int n=0; n<paths.count; n++) {
        UIColor *color = colors[n];
        UIBezierPath *path = paths[n];
        [color set];
        [path stroke];
    }
        
    self.hasDrawn=YES;
}


@end
