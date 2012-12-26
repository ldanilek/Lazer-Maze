//
//  LMView.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMView.h"

@implementation LMView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        //NSTimer *timer = [NSTimer scheduledTimerWithTimeInterval:.05 target:self selector:@selector(setNeedsDisplay) userInfo:nil repeats:YES];
        //[timer fire];
    }
    return self;
}

- (void)update {
    [self setNeedsDisplay];
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    NSArray *pathColors = [self.interpreter pathColors];
    NSArray *paths = pathColors[0];
    NSArray *colors = pathColors[1];
    for (int n=0; n<paths.count; n++) {
        UIColor *color = colors[n];
        UIBezierPath *path = paths[n];
        [color set];
        [path fill];
        [path stroke];
    }
}


@end
