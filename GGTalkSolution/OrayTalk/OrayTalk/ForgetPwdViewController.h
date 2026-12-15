//
//  ForgetPwdViewController.h
//  OrayTalk
//
//  Created by ty on 2019/11/13.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN
@protocol ForgetPwdViewControllerDelegate <NSObject>
@optional
- (void)jumpLogin;
- (void)jumpRegister;
@end

@interface ForgetPwdViewController : UIViewController
@property(nonatomic, weak) id<ForgetPwdViewControllerDelegate> delegate;

-(id)initWithAddress:(NSString *)serverAddress withPortRapidEngine:(uint)portRapidEngine;
-(id)initWithUserID:(NSString *)userID;
@end

NS_ASSUME_NONNULL_END
