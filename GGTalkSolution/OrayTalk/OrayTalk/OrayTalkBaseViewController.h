//
//  OrayTalkBaseViewController.h
//  OrayTalk
//
//  Created by Ping Zhang on 14/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <Masonry/Masonry.h>
#import "MBProgressHUD.h"
#import <TalkBase/TalkBase-Swift.h>
#import <ESFramework_M/ESFramework_M.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import "OrayTalkLoginUtility.h"
@interface OrayTalkBaseViewController : UIViewController<UITextFieldDelegate>
{
    @protected
    MBProgressHUD* viewForProcessing;
}
-(void)showValidationMSG:(NSString *)msg;
-(void)showProcessingView;
-(void)showDetailedMsg:(NSString*)detailedMessage title:(NSString*)titleMsg;
-(void)showDetailedMsg:(NSString*)detailedMessage title:(NSString*)titleMsg finished:(MBProgressHUDCompletionBlock)block;
-(void)hideProcessingView;
- (UIImage *)imageWithColor:(UIColor *)color;
-(void)initComponents;
-(void)orayTalkViewDidLoad;
-(void)orayTalkViewWillAppear:(BOOL)animated;
-(void)orayTalkViewWillDisappear:(BOOL)animated;
@end
