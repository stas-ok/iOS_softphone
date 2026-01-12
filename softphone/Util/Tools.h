//
//  AuxiliaryTools.h
//  alle-ios
//
//  Created by Stas Okunskiy on 12.11.16.
//  Copyright © 2016 Stas Okunskiy. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import <Foundation/Foundation.h>
#import <CommonCrypto/CommonDigest.h>

#include <ifaddrs.h>
#include <arpa/inet.h>
#import <netdb.h>

enum modelDevice{
    iPhone4,
    iPhone5,
    iPhone6,
    iPhone6_1,
    iPhoneX,
    iPhoneX_1,
    iPad
};

@interface NSString (MD5)
- (NSString *)MD5String;
@end

@interface Tools : NSObject <UIAlertViewDelegate>

@property (nonatomic, strong) NSArray *  ipKey;
@property (nonatomic, strong) NSMutableArray *  ipArray;
@property (nonatomic, strong) NSDictionary * ipDict;
@property (nonatomic, copy) NSString * ipv4;

+ (Tools *) shared;

- (NSString *) systemDeviceName ;

- (NSString *) stringFromDeviceToken:(NSData *)deviceToken;

- (BOOL) checkIPV4;
- (NSString *) getHostIp;
- (NSString *) getIPAddress;
- (NSString *) getWifiIPAddress;
- (enum modelDevice) isiPhone;
- (BOOL) isPlayConnect;
- (void) setPlayConnect:(BOOL)value;

/* From contact context */
- (BOOL) isBusy ;
- (void) setBusy:(BOOL)value;
- (BOOL) hasChangeDomain;
- (void) setChangeDomain:(BOOL)value ;
//- (BOOL) isMyVideos;
//- (void) setIsMyVideos:(BOOL)videos;

/* From history */
- (NSString *) latticeUri;
- (void) setLatticeUri:(NSString *)uri;

+ (NSData *)fileInDocumentFilePath:(NSString *)filePath;
+ (NSString *)fileInDocumentFilePathNow:(NSString *)filePath;
+ (void)file:(NSData *)file toDocumentDirPath:(NSString *)fileDirPath;

- (NSString *) dateFormat:(NSDate *)date;

//- (BOOL) isRunVideo;
//- (void) setVideoRun:(BOOL)run;

- (CGRect) getFrame;
- (void) setPosition:(CGRect)frame;

- (UIView *) viewPosition;
- (void) setViewPosition:(UIView *)view;

- (NSString *) scannerTel:(NSString *)phone;
- (NSString *) scannerPhone:(NSString *)phone;

- (NSString *) getNameDevice;
- (NSString *) getDevice;
- (NSString *) getModel;

- (NSString *) removeUnnecessary:(NSString *)val;
- (NSString *) phoneFormat:(NSString *)phone;
- (NSString *) phoneFormat:(NSString *)phone brackets:(BOOL)brackets;
- (UIImage *) imageWithImage:(UIImage *)image scaledToSize:(CGSize)newSize;
//- (UIImage *) getImage:(NSManagedObjectID *)objectID;
- (NSString *) dateFromString:(NSDate *)date;
- (NSString *) dateFromContactToString:(NSDate *)date;
- (UIImage *) blurredImageWithImage:(UIImage *)sourceImage;
- (UIImage *) bagImage:(CGSize)newSize;

- (void) showAlert:(NSString *)message inViewController:(UIViewController *)controller;
- (void) showAlert:(NSString *)message withTitle:(NSString *)title buttons:(NSArray *)buttons inViewController:(UIViewController *)controller;

- (NSString*) getNameWithoutPrefix: (NSString*) uri;

@end
