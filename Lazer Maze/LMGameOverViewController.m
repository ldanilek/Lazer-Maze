//
//  LMGameOverViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 2/11/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "LMGameOverViewController.h"
#import "LMButtonView.h"

@interface LMGameOverViewController () <LMButtonDelegate>

@end

@implementation LMGameOverViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#define WIN_MESSAGE @"Congratulations, you beat level %d."
#define CHALLENGE_MESSAGE @"Congratulations, you won and completed the challenge!"

#define PLAY_AGAIN_MESSAGE @"Play Again"
#define SELECT_LEVEL_MESSAGE @"Select Level"
#define NEXT_LEVEL_MESSAGE @"Next Level"

#define BUTTON_WIDTH 200
#define BUTTON_HEIGHT 50

- (void)buttonPressed:(LMButtonView *)button {
    
    NSString *buttonPressed = button.text;
    if ([buttonPressed isEqualToString:PLAY_AGAIN_MESSAGE]) {
        [self.delegate resetLevel];
    } else if ([buttonPressed isEqualToString:SELECT_LEVEL_MESSAGE]) {
        [self.delegate selectLevel];
    } else if ([buttonPressed isEqualToString:NEXT_LEVEL_MESSAGE]) {
        [self.delegate nextLevel];
    }
}

- (void)viewDidLoad
{
    CGFloat middleX = self.view.bounds.size.width/2;
    for (int i=0; i<3; i++) {
        LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(middleX-BUTTON_WIDTH/2, 50+(BUTTON_HEIGHT+20)*i, BUTTON_WIDTH, BUTTON_HEIGHT)];
        button.text=@[NEXT_LEVEL_MESSAGE, SELECT_LEVEL_MESSAGE, PLAY_AGAIN_MESSAGE][i];
        button.delegate=self;
        [self.view addSubview:button];
    }
    [super viewDidLoad];
    self.view.backgroundColor=[UIColor blueColor];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
