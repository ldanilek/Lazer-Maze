//
//  LMOptionsInfoViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 2/26/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "LMOptionsInfoViewController.h"
#import "LMButtonView.h"

@interface LMOptionsInfoViewController () <LMButtonDelegate>

@end

@implementation LMOptionsInfoViewController

- (void)buttonPressed:(LMButtonView *)button {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:NO];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSString *)text {
    NSString *text;
    switch (self.optionType) {
        case OptionColorblind:
            text=@"The Color Blind option displays object wavelengths in white above the object. These wavelengths can be used to match colors and determine whether a certain lazer will destroy a certain mirror. Another possibility for colorblind people is to invert the screen colors in system settings to create a stark contrast between red and green.";
            break;
            
        case OptionQuickRotate:
            text=@"The Quick Rotation option changes gameplay in two ways. Firstly, instead of adjusting lazers by dragging on their sides, they always point towards your finger. Secondly, after a rotation the lazer immediately deselects, instead of waiting 0.8 seconds for you to continue rotating.";
            break;
            
        default:
            abort();
            break;
    }
    return text;
}

- (void)viewWillAppear:(BOOL)animated {
    CGRect frame = CGRectMake(0, self.view.bounds.size.height/2, self.view.bounds.size.width, self.view.bounds.size.height/2);
    CGFloat textsize = 15;
    if (UIUserInterfaceIdiomPad==UIDevice.currentDevice.userInterfaceIdiom) {
        LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 10, 100, 50)];
        button.text=@"Menu";
        button.textColor=[UIColor blackColor];
        button.buttonColor=[UIColor whiteColor];
        button.delegate=self;
        [self.view addSubview:button];
        frame = CGRectMake(0, self.view.bounds.size.height/4, self.view.bounds.size.width, self.view.bounds.size.height*3/4.);
        textsize=30;
    }
    
    self.view.backgroundColor=[UIColor colorWithWhite:.2 alpha:1];
    [super viewWillAppear:animated];
    UITextView *textview = [[UITextView alloc] initWithFrame:frame];
    textview.text=[self text];
    textview.textColor=[UIColor whiteColor];
    textview.backgroundColor=[UIColor clearColor];
    textview.editable=NO;
    textview.font=[UIFont fontWithName:LAZER_MAZE_FONT size:textsize];
    [self.view addSubview:textview];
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
