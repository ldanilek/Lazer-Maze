//
//  LMLevelPickerViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMLevelPickerViewController.h"

#import "LMViewController.h"

@interface LMLevelPickerViewController ()

@end

@implementation LMLevelPickerViewController

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:^{
        
    }];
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
