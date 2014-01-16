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
    CGSize selectLevelButtonSize = CGSizeMake(200, 50);
    CGFloat selectSpacing = 10;
    CGSize doubleButtonSize = CGSizeMake(150, 40);
    CGFloat doubleButtonY = self.view.bounds.size.height*3/4-doubleButtonSize.height/2;
    CGFloat averageLevelPickerHeight = (doubleButtonY+[self titleLabel].bounds.size.height+[self titleLabel].bounds.origin.y)/2;
    LMButtonView *selectLevelButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-selectLevelButtonSize.width/2, averageLevelPickerHeight-selectLevelButtonSize.height-selectSpacing/2, selectLevelButtonSize.width, selectLevelButtonSize.height)];
    selectLevelButton.text = LEVEL_SELECT_TITLE;
    [self.view addSubview:selectLevelButton];
    selectLevelButton.delegate=self;
    
    LMButtonView *clearLevelButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-selectLevelButtonSize.width/2, averageLevelPickerHeight+selectSpacing/2, selectLevelButtonSize.width, selectLevelButtonSize.height)];
    clearLevelButton.text = CLEAR_LEVELS_SELECT_TITLE;
    [self.view addSubview:clearLevelButton];
    clearLevelButton.delegate=self;
    
    LMButtonView *optionsButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/4-doubleButtonSize.width/2, doubleButtonY, doubleButtonSize.width, doubleButtonSize.height)];
    optionsButton.text=OPTIONS_TITLE;
    optionsButton.delegate=self;
    [self.view addSubview:optionsButton];
    optionsButton.buttonColor=[UIColor blueColor];
    
    LMButtonView *howToButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width*3/4-doubleButtonSize.width/2, doubleButtonY, doubleButtonSize.width, doubleButtonSize.height)];
    howToButton.text=HOW_TO_PLAY_TITLE;
    howToButton.delegate=self;
    [self.view addSubview:howToButton];
    howToButton.buttonColor=[UIColor redColor];
    
    CGSize aboutPhysSize = CGSizeMake(300, 40);
    LMButtonView *aboutPhysButton = [[LMButtonView alloc] initWithFrame:CGRectMake(self.view.bounds.size.width/2-aboutPhysSize.width/2, self.view.bounds.size.height*7/8-aboutPhysSize.height/2, aboutPhysSize.width, aboutPhysSize.height)];
    aboutPhysButton.text=ABOUT_PHYSICS_TITLE;
    aboutPhysButton.delegate=self;
    [self.view addSubview:aboutPhysButton];
    aboutPhysButton.buttonColor=[UIColor greenColor];
    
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
