//
//  LMMenuViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMMenuViewController.h"
#import "LMHowToViewController.h"
#import "LMButtonView.h"
#import "LMLevelPickerViewController.h"

@interface LMMenuViewController () <LMButtonDelegate>

@end

@implementation LMMenuViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#define LEVEL_SELECT_TITLE @"Foggy"
#define LEVEL_SELECT_SEGUE @"Select Level"
#define OPTIONS_TITLE @"Options"
#define HOW_TO_PLAY_TITLE @"How To Play"
#define ABOUT_PHYSICS_TITLE @"About the Physics"
#define CLEAR_LEVELS_SELECT_TITLE @"Clear as space"

- (void)buttonPressed:(LMButtonView *)button {
    if ([button.text isEqualToString:LEVEL_SELECT_TITLE]) {
        [self performSegueWithIdentifier:LEVEL_SELECT_SEGUE sender:button];
    } else if ([button.text isEqualToString:HOW_TO_PLAY_TITLE]) {
        [self performSegueWithIdentifier:HOW_TO_PLAY_TITLE sender:button];
    } else if ([button.text isEqualToString:OPTIONS_TITLE]) {
        [self performSegueWithIdentifier:OPTIONS_TITLE sender:button];
    } else if ([button.text isEqualToString:ABOUT_PHYSICS_TITLE]) {
        [self performSegueWithIdentifier:ABOUT_PHYSICS_TITLE sender:button];
    } else if ([button.text isEqualToString:CLEAR_LEVELS_SELECT_TITLE]) {
        [self performSegueWithIdentifier:LEVEL_SELECT_SEGUE sender:button];
    }
}

- (UILabel *)titleLabel {
    for (UIView *view in self.view.subviews) {
        if ([view isKindOfClass:[UILabel class]]) {
            return (UILabel *)view;
        }
    }
    return nil;
}

- (void)viewDidLoad
{
    randomize();
    CGFloat fullWidth = 260;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        fullWidth = self.view.bounds.size.width-150;
    }
    UIFont *font = [UIFont fontWithName:LAZER_MAZE_FONT size:20+10*(UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM())];
    CGFloat leftX = self.view.bounds.size.width/2-fullWidth/2;
    CGFloat buttonHeight = 50+50*(UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM());
    CGFloat doubleButtonY = self.view.bounds.size.height*3/4-buttonHeight/2;
    CGFloat bottomTitleY = [self titleLabel].bounds.size.height+[self titleLabel].bounds.origin.y;
    CGFloat averageLevelPickerHeight = (doubleButtonY+bottomTitleY)/2;
    CGFloat selectSpacing = (doubleButtonY-2*buttonHeight-bottomTitleY)/3;
    CGFloat doubleWidth = (self.view.bounds.size.width-2*leftX-20)/2;
    
    LMButtonView *selectLevelButton = [[LMButtonView alloc] initWithFrame:CGRectMake(leftX, averageLevelPickerHeight-buttonHeight-selectSpacing/2, fullWidth, buttonHeight)];
    selectLevelButton.text = LEVEL_SELECT_TITLE;
    [self.view addSubview:selectLevelButton];
    selectLevelButton.delegate=self;
    selectLevelButton.radius=20;
    selectLevelButton.font=font;
    selectLevelButton.buttonColor=[UIColor colorWithWhite:.5 alpha:1];
    
    LMButtonView *clearLevelButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-fullWidth/2, averageLevelPickerHeight+selectSpacing/2, fullWidth, buttonHeight)];
    clearLevelButton.text = CLEAR_LEVELS_SELECT_TITLE;
    [self.view addSubview:clearLevelButton];
    clearLevelButton.delegate=self;
    clearLevelButton.radius=20;
    clearLevelButton.font=font;
    clearLevelButton.buttonColor=[UIColor colorWithRed:102/255. green:204/255. blue:1 alpha:1];
    clearLevelButton.starColor=[UIColor whiteColor];
    
    LMButtonView *optionsButton = [[LMButtonView alloc] initWithFrame:CGRectMake(leftX, doubleButtonY, doubleWidth, buttonHeight)];
    optionsButton.text=OPTIONS_TITLE;
    optionsButton.delegate=self;
    [self.view addSubview:optionsButton];
    optionsButton.buttonColor=[UIColor blueColor];
    optionsButton.radius=20;
    optionsButton.font=font;
    
    LMButtonView *howToButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width-leftX-doubleWidth, doubleButtonY, doubleWidth, buttonHeight)];
    howToButton.text=HOW_TO_PLAY_TITLE;
    howToButton.delegate=self;
    [self.view addSubview:howToButton];
    howToButton.buttonColor=[UIColor redColor];
    howToButton.radius=20;
    howToButton.font=font;
    
    LMButtonView *aboutPhysButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-fullWidth/2, self.view.bounds.size.height*7/8-buttonHeight/2, fullWidth, buttonHeight)];
    aboutPhysButton.text=ABOUT_PHYSICS_TITLE;
    aboutPhysButton.delegate=self;
    [self.view addSubview:aboutPhysButton];
    aboutPhysButton.buttonColor=[UIColor greenColor];
    aboutPhysButton.radius=20;
    aboutPhysButton.font=font;
    
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(LMButtonView *)sender {
    if ([segue.destinationViewController isKindOfClass:[LMHowToViewController class]]) {
        if ([[sender.currentTitle lowercaseString] rangeOfString:@"how"].length==3) {
            [(LMHowToViewController *)segue.destinationViewController setType:LMHowToInfo];
        } else if ([[sender.currentTitle lowercaseString] rangeOfString:@"about"].length==5) {
            [(LMHowToViewController *)segue.destinationViewController setType:LMAboutPhysicsInfo];
        }
    }
    if ([sender.text isEqualToString:CLEAR_LEVELS_SELECT_TITLE]) {
        [(LMLevelPickerViewController *)segue.destinationViewController setLevelType:LMLevelClear];
    } else if ([sender.text isEqualToString:LEVEL_SELECT_TITLE]) {
        [(LMLevelPickerViewController *)segue.destinationViewController setLevelType:LMLevelFoggy];
    }
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

@end
