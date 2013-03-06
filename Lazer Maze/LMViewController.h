//
//  LMViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LMObject.h"

static NSString * NSStringFromColor(LMColor color) {
    NSString *name;
    switch (color) {
        case ColorRed:
            name=@"Red";
            break;
            
        case ColorBlue:
            name=@"Blue";
            break;
            
        case ColorYellow:
            name=@"Yellow";
            break;
            
        case ColorWhite:
            name=@"White";
            break;
            
        case ColorClear:
            name=@"Clear";
            break;
            
        case ColorBlack:
            name=@"Black";
            break;
            
        case ColorDarkGray:
            name=@"Gray";
            break;
            
        case ColorLightGray:
            name=@"Gray";
            break;
            
        default:
            NSLog(@"Unknown Color");
            abort();
    }
    return name;
}

@interface LMViewController : UIViewController

- (IBAction)panOnGameView:(UIPanGestureRecognizer *)pan;
- (IBAction)rotationGesture:(UIRotationGestureRecognizer *)rotation;

- (IBAction)goToMenu:(id)sender;
- (IBAction)reset:(id)sender;
- (IBAction)displayChallenge:(id)sender;

- (IBAction)tapOnView:(UITapGestureRecognizer *)sender;

@property (nonatomic, readonly) CGFloat unitWidth;
@property (nonatomic, readonly) CGFloat unitHeight;

- (void)loadLevel:(int)levelNumber;

@property (nonatomic, weak) IBOutlet UIButton *challengeButton;

@end
