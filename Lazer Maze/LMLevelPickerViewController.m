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
#import "LMButtonView.h"

@interface LMLevelPickerViewController () <LMButtonDelegate>

@end

@implementation LMLevelPickerViewController

- (void)buttonPressed:(LMButtonView *)button {
    if ([button.text isEqualToString:@"Menu"]) {
        [self menu:button];
    } else {
        [self performSegueWithIdentifier:@"level" sender:button];
    }
}

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(LMButtonView *)buttonPressed {
    if ([buttonPressed isKindOfClass:[LMButtonView class]]) {
        NSString *buttonTitle = [buttonPressed text];
        int levelNumber = [buttonTitle intValue];
        if (levelNumber) {
            LMViewController *gameViewController = segue.destinationViewController;
            [gameViewController loadLevel:levelNumber type:self.levelType];
        }
    }
}

#define BUTTON_COUNT_HORIZ 4
#define BUTTON_COUNT_VERT 5
#define BUTTON_WIDTH 30
#define BUTTON_HEIGHT 40
#define TOP_PAD 92
#define BOTTOM_PAD 30
#define SIDE_PAD 30

#define IPAD_BUTTON_COUNT_HORIZ 4
#define IPAD_BUTTON_COUNT_VERT 5
#define IPAD_BUTTON_WIDTH 60
#define IPAD_BUTTON_HEIGHT 80
#define IPAD_TOP_PAD 92
#define IPAD_BOTTOM_PAD 60
#define IPAD_SIDE_PAD 60

- (void)createButtons {
    for (UIButton *subview in self.view.subviews) {
        if ([subview isKindOfClass:[UIButton class]] && [[subview currentTitle] intValue]) {
            subview.hidden=YES;
        }
    }
    
    int buttonCountHoriz = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BUTTON_COUNT_HORIZ : BUTTON_COUNT_HORIZ;
    int buttonCountVert = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BUTTON_COUNT_VERT : BUTTON_COUNT_VERT;
    int buttonWidth = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BUTTON_WIDTH : BUTTON_WIDTH;
    int buttonHeight = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BUTTON_HEIGHT  : BUTTON_HEIGHT;
    int topPad = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_TOP_PAD : TOP_PAD;
    int bottomPad = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_BOTTOM_PAD  : BOTTOM_PAD;
    int sidePad = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_SIDE_PAD : SIDE_PAD;
    
    int horizSpacing = (self.view.frame.size.width - sidePad*2 - buttonWidth)/(buttonCountHoriz-1) - buttonWidth;
    int vertSpacing = (self.view.frame.size.height - topPad - bottomPad - buttonHeight)/(buttonCountVert-1) - buttonHeight;
    
    CGFloat scrollHeight = self.view.bounds.size.height-topPad-bottomPad;
    UIScrollView *scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, topPad, self.view.bounds.size.width, scrollHeight)];
    int buttonPages = (self.levelType==LMLevelClear?MAX_CLEAR_LEVEL:MAX_LEVEL)/20;
    scrollView.contentSize = CGSizeMake(self.view.bounds.size.width*buttonPages, scrollHeight);
    scrollView.pagingEnabled=YES;
    for (int buttonPage = 0; buttonPage<buttonPages; buttonPage++) {
        for (int buttonHorizIndex = 0; buttonHorizIndex<buttonCountHoriz; buttonHorizIndex++) {
            CGFloat x = sidePad+buttonHorizIndex*(horizSpacing+buttonWidth) + buttonPage*self.view.bounds.size.width;
            for (int buttonVertIndex=0; buttonVertIndex<buttonCountVert; buttonVertIndex++) {
                CGFloat y = buttonVertIndex*(vertSpacing+buttonHeight);
                LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(x, y, buttonWidth, buttonHeight)];
                button.delegate=self;
                button.text=[NSString stringWithFormat:@"%d", buttonVertIndex*buttonCountHoriz+buttonHorizIndex+1+20*buttonPage];
                button.textColor=[UIColor blackColor];
                button.font=[UIFont systemFontOfSize:15+10*(UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM())];
                [scrollView addSubview:button];
            }
        }
    }
    [self.view addSubview:scrollView];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    for (LMButtonView *button in self.view.subviews) {
        if ([button isKindOfClass:[LMButtonView class]]&&![button.text isEqualToString:@"Menu"]) {
            BOOL available = [LMLevel completedLevel:[[button text] intValue]-1 type:self.levelType];
            [button setUserInteractionEnabled:available];
            button.alpha=1-ABS(1-available)/2.0;
            BOOL challengeComplete = [LMLevel completedChallengeForLevel:[[button text] intValue] type:self.levelType];
            if (challengeComplete) {
                button.textColor=[UIColor darkGrayColor];
                button.buttonColor=[UIColor yellowColor];
            }
            [button setNeedsDisplay];
        }
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 30, 60, 30)];
    menu.font=[UIFont systemFontOfSize:16];
    menu.text=@"Menu";
    menu.delegate=self;
    [self.view addSubview:menu];
    [self createButtons];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

@end
