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

- (void)update {
    if (![self.interpreter gameIsOver]) {
        if (self.type==DisplayForeground) {
            static BOOL hasDrawn = NO;
            if (!hasDrawn) {
                hasDrawn = YES;
                [self setNeedsDisplay];
            }
        } else if (self.type==DisplayBackground) {
            static BOOL hasDrawnB = NO;
            if (!hasDrawnB) {
                hasDrawnB = YES;
                [self setNeedsDisplay];
            }
        } else {
            [self setNeedsDisplay];
        }
    }
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    [self.interpreter prepareForDrawing];
    
    if (self.type==DisplayForeground) { //unchanging
        
        NSArray *pathColors = [self.interpreter unchangingPathColors];
        NSArray *paths = pathColors[0];
        NSArray *colors = pathColors[1];
        for (int n=0; n<paths.count; n++) {
            UIColor *color = colors[n];
            UIBezierPath *path = paths[n];
            [color set];
            [path fill];
            [path stroke];
        }
        
    //changing
    } else if (self.type==DisplayBackground) {
        
        NSArray *pathColors = [self.interpreter backgroundPathColors];
        NSArray *paths = pathColors[0];
        NSArray *colors = pathColors[1];
        for (int n=0; n<paths.count; n++) {
            UIColor *color = colors[n];
            UIBezierPath *path = paths[n];
            [color set];
            [path fill];
            [path stroke];
        }
        
    } else {
    
        NSArray *pathColors = [self.interpreter changingPathColors];
        
        NSArray *paths = pathColors[0];
        NSArray *colors = pathColors[1];
        for (int n=0; n<paths.count; n++) {
            UIColor *color = colors[n];
            UIBezierPath *path = paths[n];
            [color set];
            [path fill];
            UIBezierPath *strokePath = [self.interpreter strokedPathForIndex:n];
            [strokePath stroke];
        }
    }
}


@end
