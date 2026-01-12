//
//  UIViewController+PreviousViewController.m
//  softphone
//
//  Created by Anton Shavarin on 28/01/2019.
//  Copyright © 2019 Firma «Svetets LTD». All rights reserved.
//

#import "UIViewController+PreviousViewController.h"

@implementation UIViewController (PreviousViewController)

- (UIViewController*) PreviousViewController {
    if (self.navigationController != nil) {
        if (self.navigationController.viewControllers != nil) {
            NSArray <UIViewController*>* stack = self.navigationController.viewControllers;
            
            for (int i=stack.count-1; i>0; --i) {
                if (stack[i] == self) {
                    return stack[i-1];
                }
            }
        }
    }

    return nil;
}

@end
