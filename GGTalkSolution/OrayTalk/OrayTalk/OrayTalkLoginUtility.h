//
//  OrayTalkLoginUtility.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/11/20.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <ESFramework_M/ESFramework_M.h>


#import "Event2ChatFormBridge.h"
#import "OrayTalkLoginUtility.h"
#import <OrayTalkGUI/OrayTalkGUI-Swift.h>
#define RGBCOLOR(r,g,b) [UIColor colorWithRed:(r)/255.0f green:(g)/255.0f blue:(b)/255.0f alpha:1]
@class Event2ListViewBridge;
@class OrayTalkUITabBarController;
NS_ASSUME_NONNULL_BEGIN

@interface OrayTalkLoginUtility : NSObject
@property(strong, nonatomic)NSMutableArray<id<RapidPassiveEngineDelegate>>* rapidEngineDelegateArray;
@property(strong, nonatomic)NSMutableArray<id<ContactsOutterDelegate>>* contactsOutterDelegateArray;
@property(strong, nonatomic)NSMutableArray<id<FileOutterDelegate>>* fileOutterDelegateArray;
@property(strong, nonatomic)NSMutableArray<id<FileTransferingDelegate>>* fileTransDelegateForReceive;
@property(strong, nonatomic)NSMutableArray<id<FileTransferingDelegate>>* fileTransDelegateForSend;
@property(strong, nonatomic)NSMutableArray<id<BasicOutterDelegate>>* basicOutterDelegateArray;
@property(nonatomic)uint portRapidEngine;
@property(nonatomic)uint portOMCS;
@property(strong, nonatomic)Event2ListViewBridge* eventChatListBridge;
@property(strong, nonatomic)Event2ChatFormBridge* eventChatFormBridge;
@property(strong, nonatomic)ComplexCustomizeHandler* complexHandler;
@property(strong, nonatomic)RecentListViewControllerNotify* notify;
@property(strong, nonatomic)NSMutableArray<id<CustomizeHandlerDelegate>>* customizeHandleDelegateArray;
@property(strong, nonatomic)id<IChatFormViewController> controllerManager;
@property(strong, nonatomic)TalkBaseHelper* talkBaseHelper;
@property(strong, class, readonly, nonatomic)OrayTalkLoginUtility* sharedInstance;
@property(strong, readonly, nonatomic)LogonUsersList* logonUserList;
@property(strong, readonly, nonatomic)RapidPassiveEngine* socketEngine;
@property(strong, readonly, nonatomic)RapidPassiveEngine* socketEngineForRegister;
@property(nonatomic, readonly)BOOL isPhoneX;
@property(nonatomic, readonly)CGSize screenBound;
@property(nonatomic, readonly)AppleDeviceModelType deviceModelType;
@property(nonatomic, readonly, strong)TalkBaseInfoTypes* talkBaseInfoTypes;
@property(nonatomic, readonly, strong)ResourceCenter* resourceCenter;
@property(nonatomic, readonly, strong)ClientGlobalCache* clientClobalCache;
@property(atomic, copy)NSString* xgToken;
@property(atomic, copy)NSString* deviceToken;
@property(atomic, copy)NSString* logonUserId;
+(void)executeToUpdateUI: (void(^)())updateUIBlock;
-(void)loginToServer:(NSString*)userId password:(NSString*)password serverAddr:(NSString*)serverAddr withRootWindow:(UIWindow*)window withSavedUserList:(nullable LogonUsersList*)loginUserList loginResultCallback:(nullable void(^)(BOOL success,  NSString* __nullable error))loginCallback;
-(UINavigationController*)getNavigationViewController;
-(id<IOrayTalkOrgItem>)getStartOrgInViewWithUser:(id<IOrayTalkUser>)user fromArray:(NSArray<IOrayTalkOrgItem> *)orgList;
-(void)closeConnectionForESOMCS;

-(void)closeConnectionForOMCS;
//-(NSMutableArray<id<IOrayTalkGroup>>*)buildGroupEntityListFromData:(NSData *)data;
//-(NSData *)buildNSDataFromArrayOfNSString:(NSArray<NSString *> *)stringArray;
//-(NSMutableArray<id<IOrayTalkUser>>*)buildUserEntityListFromData:(NSData *)data;
@end

NS_ASSUME_NONNULL_END
