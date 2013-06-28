//
//  LMLevelPickerViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMLevelPickerViewController.h"

#import "LMViewController.h"
#import "LMLevel.h"

@interface LMLevelPickerViewController ()

@end

@implementation LMLevelPickerViewController

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    UIButton *buttonPressed = sender;
    if ([buttonPressed isKindOfClass:[UIButton class]]) {
        NSString *buttonTitle = [[buttonPressed titleLabel] text];
        int levelNumber = [buttonTitle intValue];
        if (levelNumber) {
            LMViewController *gameViewController = segue.destinationViewController;
            [gameViewController loadLevel:levelNumber];
        }
    }
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    for (UIButton *button in self.view.subviews) {
        if ([button isKindOfClass:[UIButton class]] && [[button currentTitle] intValue]) {
            BOOL available = [LMLevel completedLevel:[[button currentTitle] intValue]-1];
            [button setUserInteractionEnabled:available];
            button.alpha=1-ABS(1-available)/2.0;
            BOOL challengeComplete = [LMLevel completedChallengeForLevel:[[button currentTitle] intValue]];
            if (challengeComplete) {
                button.titleLabel.textColor=[UIColor yellowColor];
            }
        }
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
