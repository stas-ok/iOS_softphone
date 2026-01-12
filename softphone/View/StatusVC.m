//
//  StatusVC.m
//  x-phone
//
//  Created by Stas Okunskiy on 24.08.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import "StatusVC.h"
#import "MZFormSheetController.h"

@interface StatusVC ()

@end

@implementation StatusVC


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.

    self.view.backgroundColor = [UIColor clearColor];
//    UIVisualEffectView *blurEffectView = [self blurEffectView:self.view.frame];
//    [self.view addSubview:blurEffectView];
}

- (UIVisualEffectView *) blurEffectView:(CGRect)bounds  {
    
    if (!UIAccessibilityIsReduceTransparencyEnabled()) {
        
        UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleExtraLight];
        UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
        effectView.frame = bounds;
        effectView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        effectView.alpha = 1.0f;
        return effectView;
    }else{
        return nil;
    }
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
   
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    // [self.blurView removeFromSuperview];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    //#warning Incomplete implementation, return the number of sections
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    //#warning Incomplete implementation, return the number of rows
    return 1;
}

/* */
 - (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
     UITableViewCell *cell = indexPath.section == 0 ?
     [tableView dequeueReusableCellWithIdentifier:@"online" forIndexPath:indexPath] :
     [tableView dequeueReusableCellWithIdentifier:@"offline" forIndexPath:indexPath];

 
 // Configure the cell...
 
 return cell;
 }

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    DDLogDebug(@"\n\n didSelectRowAtIndexPath -> %@ \n\n", indexPath);
        if (indexPath.section == 0) {
            [[Sip instance] setAvailableStatus:YES];
        }else{
            [[Sip instance] setAvailableStatus:NO];
        }
    [self dismissFormSheetControllerAnimated:YES completionHandler:nil];
}

@end
