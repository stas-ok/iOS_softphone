//
//  MZFormSheetBackgroundWindow.m
//  MZFormSheetControllerExample
//
//  Created by Michał Zaborowski on 31.08.2013.
//  Copyright (c) 2013 Michał Zaborowski. All rights reserved.
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.

#import "MZFormSheetBackgroundWindow.h"
#import <QuartzCore/QuartzCore.h>


#define USE_GPUIMAGE 1

#if USE_GPUIMAGE
#import "GPUImage.h"
#else
#import "UIImage+Additional.h"
#endif




CGFloat const MZFormSheetControllerDefaultBackgroundOpacity = 0.5;
CGFloat const MZFormSheetControllerDefaultBackgroundBlurRadius = 2.0;
CGFloat const MZFormSheetControllerDefaultBackgroundBlurSaturation = 1.0;

UIWindowLevel const MZFormSheetBackgroundWindowLevelAboveStatusBar = 1002;
UIWindowLevel const MZFormSheetBackgroundWindowLevelBelowStatusBar = 2;

extern CGFloat MZFormSheetControllerWindowTag;

static CGFloat const UIInterfaceOrientationAngleOfOrientation(UIInterfaceOrientation orientation) {
    switch (orientation)
    {
        case UIInterfaceOrientationPortraitUpsideDown: return M_PI;
        case UIInterfaceOrientationLandscapeLeft: return -M_PI_2;
        case UIInterfaceOrientationLandscapeRight: return M_PI_2;
        default: return 0.0f;
    }
}

static UIInterfaceOrientationMask const UIInterfaceOrientationMaskFromOrientation(UIInterfaceOrientation orientation) {
    return 1 << orientation;
}

#pragma mark - MZFormSheetBackgroundWindow

@interface MZFormSheetBackgroundWindow()
@property (nonatomic, strong) UIImageView *backgroundImageView;
@property (nonatomic, assign, getter = isUpdatingBlur) BOOL updatingBlur;

@property (nonatomic, assign) BOOL disableBlurUpdate;
@end

@implementation MZFormSheetBackgroundWindow
@synthesize backgroundColor = _backgroundColor;

#pragma mark - Class methods

+ (void)initialize
{
    if (self == [MZFormSheetBackgroundWindow class]) {
        [[self appearance] setBackgroundColor:[UIColor colorWithWhite:0 alpha:MZFormSheetControllerDefaultBackgroundOpacity]];
        [[self appearance] setBackgroundBlurEffect:YES];
        [[self appearance] setBlurRadius:MZFormSheetControllerDefaultBackgroundBlurRadius];
        [[self appearance] setBlurSaturation:MZFormSheetControllerDefaultBackgroundBlurSaturation];
        [[self appearance] setWindowLevel:MZFormSheetBackgroundWindowLevelBelowStatusBar];
        [[self appearance] setDynamicBlur:NO];
        [[self appearance] setDynamicBlurInterval:0.0f];
    }
}

+ (id)appearance
{
    return [MZAppearance appearanceForClass:[self class]];
}



+ (UIImage *)screenshot
{
    // Create a graphics context with the target size
    // On iOS 4 and later, use UIGraphicsBeginImageContextWithOptions to take the scale into consideration
    // On iOS prior to 4, fall back to use UIGraphicsBeginImageContext
    CGSize imageSize = [[UIScreen mainScreen] bounds].size;
    if (NULL != &UIGraphicsBeginImageContextWithOptions)
        UIGraphicsBeginImageContextWithOptions(imageSize, NO, 0);
    else
        UIGraphicsBeginImageContext(imageSize);

    CGContextRef context = UIGraphicsGetCurrentContext();

    // Iterate over every window from back to front
    for (UIWindow *window in [[UIApplication sharedApplication] windows])
    {
        if ((![window respondsToSelector:@selector(screen)] || [window screen] == [UIScreen mainScreen]) && window.tag != MZFormSheetControllerWindowTag && ![window isKindOfClass:[MZFormSheetBackgroundWindow class]])
        {
            // -renderInContext: renders in the coordinate space of the layer,
            // so we must first apply the layer's geometry to the graphics context
            CGContextSaveGState(context);
            // Center the context around the window's anchor point
            CGContextTranslateCTM(context, [window center].x, [window center].y);
            // Apply the window's transform about the anchor point
            CGContextConcatCTM(context, [window transform]);
            // Offset by the portion of the bounds left of and above the anchor point
            CGContextTranslateCTM(context,
                                  -[window bounds].size.width * [[window layer] anchorPoint].x,
                                  -[window bounds].size.height * [[window layer] anchorPoint].y);

          
            // updated by Sergey Mikhailov
            if( [window respondsToSelector:@selector(drawViewHierarchyInRect:afterScreenUpdates:)])
            {
              //superfast ios 7 way
              [window drawViewHierarchyInRect:window.bounds afterScreenUpdates:NO];
            }
            else
            {
              // Render the layer hierarchy to the current context
              [[window layer] renderInContext:context];
            }

            // Restore the context
            CGContextRestoreGState(context);
        }
    }

    // Retrieve the screenshot image
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

#pragma mark - Setters

- (void)setSupportedInterfaceOrientations:(UIInterfaceOrientationMask)supportedInterfaceOrientations
{
    _supportedInterfaceOrientations = supportedInterfaceOrientations;

    [self rotateWindow];
}

- (void)setBackgroundColor:(UIColor *)backgroundColor
{
    _backgroundColor = backgroundColor;
    [super setBackgroundColor:backgroundColor];
}

- (void)setBackgroundImage:(UIImage *)backgroundImage
{
    if (self.backgroundImageView) {
        self.backgroundImageView.image = backgroundImage;
    } else {
        _backgroundImage = backgroundImage;
    }
    
}

- (void)setBackgroundBlurEffect:(BOOL)backgroundBlurEffect
{
    if (_backgroundBlurEffect && !backgroundBlurEffect) {
        self.backgroundImageView.image = [[UIImage alloc] init];
    }

    _backgroundBlurEffect = backgroundBlurEffect;

    if (backgroundBlurEffect) {
        [self updateBlur];
    }
    if (self.dynamicBlur) {
        [self updateBlurAsynchronously];
    }
}

- (void)setDynamicBlur:(BOOL)dynamicBlur
{
    if (_dynamicBlur != dynamicBlur) {
        _dynamicBlur = dynamicBlur;
        if (dynamicBlur)
        {
            [self updateBlurAsynchronously];
        }
    }
}

#pragma mark - Getters

- (UIColor *)backgroundColor
{
    return _backgroundColor;
}

#pragma mark - Initializers

- (instancetype)initWithFrame:(CGRect)frame
{
    if (self = [super initWithFrame:frame]) {
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.opaque = NO;
        self.disableBlurUpdate = YES;
        id appearance = [[self class] appearance];
        [appearance applyInvocationTo:self];

        _supportedInterfaceOrientations = UIInterfaceOrientationMaskAll;

        _backgroundImageView = [[UIImageView alloc] initWithFrame:frame];
        _backgroundImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;

        _backgroundImageView.image = _backgroundImage;

        [self addSubview:_backgroundImageView];

        [_backgroundImageView addObserver:self forKeyPath:@"image" options:NSKeyValueObservingOptionNew context:NULL];

        self.disableBlurUpdate = NO;
        [self rotateWindow];
      

        [[UIDevice currentDevice] beginGeneratingDeviceOrientationNotifications];

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(didChangeStatusBarNotificationHandler:)
                                                     name:UIApplicationDidChangeStatusBarOrientationNotification
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(didChangeStatusBarNotificationHandler:)
                                                     name:UIApplicationDidChangeStatusBarFrameNotification
                                                   object:nil];

        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(didOrientationChangeNotificationHandler:)
                                                     name:UIDeviceOrientationDidChangeNotification
                                                   object:nil];

    }
    return self;
}

#pragma mark - Notification handlers

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    if ([object isEqual:self.backgroundImageView] && [keyPath isEqualToString:@"image"])
    {
        _backgroundImage = change[@"new"];
    }
}

- (void)didOrientationChangeNotificationHandler:(NSNotification *)notification
{
    [self rotateWindow];
}

- (void)didChangeStatusBarNotificationHandler:(NSNotification *)notification
{
    // This notification is inside an animation block
    [self rotateWindow];
}

#pragma mark - Blur

#if USE_GPUIMAGE
static CGFloat const degreesToRadians(CGFloat degrees) {
  return degrees * M_PI / 180;
}
- (UIImageOrientation) gpuImageOrientation
{
  UIImageOrientation imageOrientation = UIImageOrientationLeft;
	switch ([self windowOrientation])
  {
		case UIDeviceOrientationPortrait:
			imageOrientation = UIImageOrientationUp;
			break;
		case UIDeviceOrientationPortraitUpsideDown:
			imageOrientation = UIImageOrientationDown;
			break;
		case UIDeviceOrientationLandscapeLeft:
			imageOrientation = UIImageOrientationLeft;
			break;
		case UIDeviceOrientationLandscapeRight:
			imageOrientation = UIImageOrientationRight;
			break;
		default:
			imageOrientation = UIImageOrientationUp;
			break;
	}
  return imageOrientation;
}

#endif

- (UIImage *)rotateImageToStatusBarOrientation:(UIImage *)image
{
#if USE_GPUIMAGE
  CGFloat degrees = 0.0f;
  if ([self windowOrientation] == UIInterfaceOrientationLandscapeLeft) {
    degrees = 90.0f;
  } else if ([self windowOrientation] == UIInterfaceOrientationLandscapeRight) {
    degrees = -90.0f;
  } else if ([self windowOrientation] == UIInterfaceOrientationPortraitUpsideDown) {
    degrees = 180.0f;
  }
  if( degrees)
  {
    GPUImagePicture * gpuImage = [[GPUImagePicture alloc] initWithImage: image];
    GPUImageTransformFilter * transformFilter = [[GPUImageTransformFilter alloc] init];
    transformFilter.affineTransform = CGAffineTransformMakeRotation(degreesToRadians(degrees));
    /*[transformFilter prepareForImageCapture];*/
    [transformFilter useNextFrameForImageCapture];
    [gpuImage addTarget:transformFilter];
    [gpuImage processImage];
   /* return [transformFilter imageFromCurrentlyProcessedOutputWithOrientation: [self gpuImageOrientation]];*/
    return  [transformFilter imageFromCurrentFramebufferWithOrientation:[self gpuImageOrientation]];
  }
  return image;
#else
    if ([self windowOrientation] == UIInterfaceOrientationLandscapeLeft) {
        return [image imageRotatedByDegrees:90];
    } else if ([self windowOrientation] == UIInterfaceOrientationLandscapeRight) {
        return [image imageRotatedByDegrees:-90];
    } else if ([self windowOrientation] == UIInterfaceOrientationPortraitUpsideDown) {
        return [image imageRotatedByDegrees:180];
    }
    return image;
#endif
}

- (void)updateBlur
{
  if( self.disableBlurUpdate ) return;
  UIImage * screenshot = [MZFormSheetBackgroundWindow screenshot];
  UIImage * blurredImage = nil;
//  DDLogDebug(@"Screenshot size %0.fx%0.f scale:%0.1f", screenshot.size.width, screenshot.size.height, screenshot.scale);
#if USE_GPUIMAGE
  UIApplicationState appState = [[UIApplication sharedApplication] applicationState];
  if( appState != UIApplicationStateBackground)
  {
    /* replaced with GPUImage blur by SergeyMikhailov */
    GPUImagePicture * gpuImage = [[GPUImagePicture alloc] initWithImage: screenshot];
    GPUImageGaussianBlurFilter * blurFilter = [[GPUImageGaussianBlurFilter alloc ] init];
    blurFilter.blurRadiusInPixels = self.blurRadius;
    /*[blurFilter prepareForImageCapture];*/
    [blurFilter useNextFrameForImageCapture];
    [gpuImage addTarget:blurFilter];
    [gpuImage processImage];
    
    /*blurredImage = [blurFilter imageFromCurrentlyProcessedOutputWithOrientation: [self gpuImageOrientation]];*/
    blurredImage = [blurFilter imageFromCurrentFramebufferWithOrientation:[self gpuImageOrientation]];
    if( self.blurMaskImage)
    {
      CGRect imageRect = { CGPointZero, blurredImage.size };
      
      // Set up output context.
      UIGraphicsBeginImageContextWithOptions(blurredImage.size, NO, [[UIScreen mainScreen] scale]);
      CGContextRef outputContext = UIGraphicsGetCurrentContext();
      CGContextScaleCTM(outputContext, 1.0, -1.0);
      CGContextTranslateCTM(outputContext, 0, -blurredImage.size.height);
      
      // Draw base image.
      CGContextDrawImage(outputContext, imageRect, blurredImage.CGImage);
      CGContextClipToMask(outputContext, imageRect, self.blurMaskImage.CGImage);
      
      // Output image is ready.
      blurredImage = UIGraphicsGetImageFromCurrentImageContext();
      UIGraphicsEndImageContext();
    }
  }
#else
  UIImage *blurredImage = [screenshot blurredImageWithRadius:self.blurRadius tintColor:self.blurTintColor saturationDeltaFactor:self.blurSaturation maskImage:self.blurMaskImage];
#endif
  //DDLogDebug(@"blurredImage size %0.fx%0.f scale: %.1f", blurredImage.size.width, blurredImage.size.height, blurredImage.scale);
  self.backgroundImageView.image = [self rotateImageToStatusBarOrientation:blurredImage];
}


- (void)updateBlurAsynchronously
{
    if (self.dynamicBlur && !self.isUpdatingBlur && self.backgroundBlurEffect)
    {
        UIImage *snapshot = [self rotateImageToStatusBarOrientation:[MZFormSheetBackgroundWindow screenshot]];
      __weak MZFormSheetBackgroundWindow * safeSelf = self;
      
        self.updatingBlur = YES;
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_LOW, 0), ^{

#if USE_GPUIMAGE
          /* replaced with GPUImage blur by SergeyMikhailov */
          /* process with GPU */
          GPUImagePicture * gpuImage = [[GPUImagePicture alloc] initWithImage: snapshot];
          GPUImageGaussianBlurFilter * blurFilter = [[GPUImageGaussianBlurFilter alloc ] init];
          blurFilter.blurRadiusInPixels = safeSelf.blurRadius;
          /*[blurFilter prepareForImageCapture];*/
          [blurFilter useNextFrameForImageCapture];
          [gpuImage addTarget:blurFilter];
          [gpuImage processImage];
          //UIImage * blurredImage = [blurFilter imageFromCurrentlyProcessedOutput];
          UIImage * blurredImage = [blurFilter imageFromCurrentFramebuffer];
#else
          UIImage *blurredImage = [snapshot blurredImageWithRadius:safeSelf.blurRadius tintColor:safeSelf.blurTintColor saturationDeltaFactor:safeSelf.blurSaturation maskImage:safeSelf.blurMaskImage];
#endif
            dispatch_sync(dispatch_get_main_queue(), ^{

                safeSelf.updatingBlur = NO;
                if (safeSelf.dynamicBlur)
                {
                    safeSelf.backgroundImageView.image = blurredImage;
                    if (safeSelf.dynamicBlurInterval)
                    {
                        [safeSelf performSelector:@selector(updateBlurAsynchronously) withObject:nil
                                   afterDelay:safeSelf.dynamicBlurInterval inModes:@[NSDefaultRunLoopMode, UITrackingRunLoopMode]];
                    }
                    else
                    {
                        [safeSelf performSelectorOnMainThread:@selector(updateBlurAsynchronously) withObject:nil
                                            waitUntilDone:NO modes:@[NSDefaultRunLoopMode, UITrackingRunLoopMode]];
                    }
                }
            });
        });
    }
}

#pragma mark - Window rotations

- (void)rotateWindow
{
    if (self.backgroundBlurEffect) {
        [self updateBlur];
    }

    CGFloat angle = UIInterfaceOrientationAngleOfOrientation([self windowOrientation]);
    CGAffineTransform transform = CGAffineTransformMakeRotation(angle);

    [self makeTransform:transform forView:self.backgroundImageView inFrame:self.bounds];
}

- (void)makeTransform:(CGAffineTransform)transform forView:(UIView *)view inFrame:(CGRect)frame
{
    if(!CGAffineTransformEqualToTransform(view.transform, transform)) {
        view.transform = transform;
    }

    if(!CGRectEqualToRect(view.frame, frame)) {
        view.frame = frame;
    }
}

- (UIInterfaceOrientation)windowOrientation
{
    UIInterfaceOrientation statusBarOrientation = [[UIApplication sharedApplication] statusBarOrientation];
    UIInterfaceOrientationMask statusBarOrientationAsMask = UIInterfaceOrientationMaskFromOrientation(statusBarOrientation);

    if(self.supportedInterfaceOrientations & statusBarOrientationAsMask) {
        return statusBarOrientation;
        
    } else {
        if(self.supportedInterfaceOrientations & UIInterfaceOrientationMaskPortrait) {
            return UIInterfaceOrientationPortrait;
            
        } else if(self.supportedInterfaceOrientations & UIInterfaceOrientationMaskLandscapeLeft) {
            return UIInterfaceOrientationLandscapeLeft;
            
        } else if(self.supportedInterfaceOrientations & UIInterfaceOrientationMaskLandscapeRight) {
            return UIInterfaceOrientationLandscapeRight;
            
        } else {
            return UIInterfaceOrientationPortraitUpsideDown;
        }
    }
}

#pragma mark - Dealloc

- (void)dealloc
{
    [self.backgroundImageView removeObserver:self forKeyPath:@"image"];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIApplicationDidChangeStatusBarOrientationNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIApplicationDidChangeStatusBarFrameNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIDeviceOrientationDidChangeNotification object:nil];

    [[UIDevice currentDevice] endGeneratingDeviceOrientationNotifications];
}

@end
