//
//  LMMenuViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMMenuViewController.h"
#import "LMHowToViewController.h"

@interface LMMenuViewController ()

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

- (void)viewDidLoad
{
    randomize();
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(UIButton *)sender {
    if ([segue.destinationViewController isKindOfClass:[LMHowToViewController class]]) {
        if ([[sender.currentTitle lowercaseString] rangeOfString:@"how"].length==3) {
            [(LMHowToViewController *)segue.destinationViewController setType:LMHowToInfo];
        } else if ([[sender.currentTitle lowercaseString] rangeOfString:@"about"].length==5) {
            [(LMHowToViewController *)segue.destinationViewController setType:LMAboutPhysicsInfo];
        }
    }
}

@end
