//
//  LMViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LMObject.h"
@class LMButtonView;
#import "LMLevel.h"

@interface LMViewController : UIViewController

- (IBAction)panOnGameView:(UIPanGestureRecognizer *)pan;
- (IBAction)rotationGesture:(UIRotationGestureRecognizer *)rotation;

- (IBAction)goToMenu:(id)sender;
- (IBAction)reset:(id)sender;
- (IBAction)displayChallenge:(id)sender;

- (IBAction)tapOnView:(UITapGestureRecognizer *)sender;

@property (nonatomic, readonly) CGFloat unitWidth;
@property (nonatomic, readonly) CGFloat unitHeight;

- (void)loadLevel:(int)levelNumber type:(LMLevelType)type;

@property (nonatomic, strong) IBOutlet LMButtonView *challengeButton;

@property (nonatomic, strong) IBOutlet UIView *nameView;

@end
