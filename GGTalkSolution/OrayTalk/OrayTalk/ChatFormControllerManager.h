//
//  ViewControllerUtilities.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 10/12/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <ESFramework_M/ESFramework_M.h>
#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <ESFrameworkBoots_M/ObjectManager.h>
#import <TalkBase/TalkBase-Swift.h>
#define RGBCOLOR(r,g,b) [UIColor colorWithRed:(r)/255.0f green:(g)/255.0f blue:(b)/255.0f alpha:1]

@class ResourceCenter;
@class AddFriendRequestListViewController;
@class AddGroupRequestListViewController;

@interface ChatFormControllerManager<__covariant TUser : id<IOrayTalkUser>, __covariant TGroup : id<IOrayTalkGroup>, __covariant TOrg : id<IOrayTalkOrgItem>> : NSObject<IChatFormViewController, IUserNameGetter, UINavigationControllerDelegate>
{
    ObjectManager<NSString*, id<IChatForm>>* _chatFormControllerManager;
    ResourceCenter* _resourceCenter;
    UINavigationController* _navigationController;
    
    NSObject<IFriendChatForm>* mediaCommunicateViewController;
    NSObject<IGroupChatForm>* mediaCommunicateGroupChatViewController;
}
-(void)initWitchResourceCenter:(ResourceCenter*)resource navigationController:(UINavigationController*)navigation;

@end

