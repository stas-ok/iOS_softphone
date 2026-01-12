//
//  WelcomePageViewController.m
//  softphone
//
//  Created by Anton Shavarin on 26/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "WelcomePageViewController.h"

@interface WelcomePageViewController ()

@property (nonatomic, strong) UIPageViewController *pageViewController;

@end

@implementation WelcomePageViewController

NSArray<NSString*>* pageTitles;
NSArray<NSString*>* pageImages;

NSUInteger currentPageIndex;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    pageTitles = @[NSLocalizedString(@"welcome1", @"first screen"), NSLocalizedString(@"welcome2", @"second screen"), NSLocalizedString(@"welcome3", @"third screen"), NSLocalizedString(@"welcome4", @"forth screen"), NSLocalizedString(@"welcome5", @"fifth screen")];
    pageImages = @[@"welcome_screen_1.png", @"welcome_screen_2.png", @"welcome_screen_3.png", @"welcome_screen_4.png", @"welcome_screen_5.png"];
    
    currentPageIndex = SettingsManager.sharedSettingsManager.WelcomeScreenIndex;
    WelcomeViewController* initialVC = (WelcomeViewController*) [self viewControllerAtIndex:currentPageIndex];
    NSArray* welcomeViewContollers = [NSArray arrayWithObject:initialVC];
    
    [self setViewControllers:welcomeViewContollers direction:UIPageViewControllerNavigationDirectionForward animated:YES completion:nil];
    
    [self addButtonEvents:initialVC];
    self.dataSource = self;
}

#pragma mark - PageViewController DataSource
- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerAfterViewController:(UIViewController *)viewController {
    
    currentPageIndex = ((WelcomeViewController*) viewController).pageIndex;
    
    if (currentPageIndex == NSNotFound) {
        return nil;
    }
    
    currentPageIndex++;
    if (currentPageIndex == [pageTitles count]) {
        return nil;
    }
    
    return [self viewControllerAtIndex:currentPageIndex];
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerBeforeViewController:(UIViewController *)viewController {
    
    currentPageIndex = ((WelcomeViewController*) viewController).pageIndex;
    
    if ((currentPageIndex == 0) || (currentPageIndex == NSNotFound)) {
        return nil;
    }
    
    currentPageIndex--;
    if (currentPageIndex == [pageTitles count]) {
        return nil;
    }
    return [self viewControllerAtIndex:currentPageIndex];
}

// private helper
- (WelcomeViewController *)viewControllerAtIndex:(NSUInteger)index
{
    if (([pageTitles count] == 0) || (index >= [pageTitles count])) {
        return nil;
    }
    
    // Create a new view controller and pass suitable data.
    WelcomeViewController *pageContentViewController = [self.storyboard instantiateViewControllerWithIdentifier:@"WelcomeViewController"];
    // Call for viewDidLoad
    [pageContentViewController view];
    pageContentViewController.mainImageView.image = [UIImage imageNamed:pageImages[index]];
    pageContentViewController.descriptionTextView.text = pageTitles[index];
    pageContentViewController.pageIndex = index;
    pageContentViewController.mainPageControl.currentPage = index;
    [self addButtonEvents:pageContentViewController];
    
    // remove skip button, change next
    if (index == pageTitles.count - 1) {
        [pageContentViewController.buttonSkip setHidden:YES];
        [pageContentViewController.buttonNext setTitle:NSLocalizedString(@"Start", @"Start") forState:UIControlStateNormal];
    }
    else if([pageContentViewController.buttonSkip isHidden]) {
        [pageContentViewController.buttonSkip setHidden:NO];
        [pageContentViewController.buttonNext setTitle:NSLocalizedString(@"Next", @"Next") forState:UIControlStateNormal];
    }
    
    return pageContentViewController;
}

- (IBAction)buttonNextTap:(id)sender {
    if (currentPageIndex < pageTitles.count - 1) {
        WelcomeViewController *nextController = [self viewControllerAtIndex:++currentPageIndex];
        if (nextController) {
            NSArray *viewControllers = @[nextController];
            // This changes the View Controller and calls the presentationIndexForPageViewController datasource method
            [self addButtonEvents:nextController];
            [self setViewControllers:viewControllers
                           direction:UIPageViewControllerNavigationDirectionForward
                            animated:YES
                          completion:nil];
        }
    }
    else {
        // this is start button
        // navigate from here
        [self navigateToMainView];
    }
}

- (IBAction)buttonSkipTap: (id)sender {
    // close this view an navigate to main
    [self navigateToMainView];
}

- (void) addButtonEvents: (WelcomeViewController*) controller {
    [controller.buttonNext addTarget:self action:@selector(buttonNextTap:) forControlEvents:UIControlEventTouchUpInside];
    [controller.buttonSkip addTarget:self action:@selector(buttonSkipTap:) forControlEvents:UIControlEventTouchUpInside];
}

#pragma mark - Navigation

- (void) navigateToMainView {
    // we won't see welcome screen after that
    currentPageIndex = 4;
    
    if (SettingsManager.sharedSettingsManager.hasCredentials) {
        TabBarController *tabVC = [self.storyboard instantiateViewControllerWithIdentifier:@"tabVC"];
        [AppDelegate.shared.window setRootViewController:tabVC];
        [AppDelegate.shared.window makeKeyAndVisible];
    }
    else {
        UINavigationController* loginNavigationVC = [self.storyboard instantiateViewControllerWithIdentifier:@"loginNavigation"];
        [AppDelegate.shared.window setRootViewController:loginNavigationVC];
        [AppDelegate.shared.window makeKeyAndVisible];
    }
}

- (void)viewWillDisappear:(BOOL)animated {
    // save index. In case we've closed the welcome screen without tapping 'skip' or 'start', it'll be shown again, starting from required page.
    [SettingsManager.sharedSettingsManager saveParameter:kWelcomeScreenIndex withValue:[NSNumber numberWithLong:currentPageIndex]];
    [SettingsManager.sharedSettingsManager saveSettings];
}



@end
