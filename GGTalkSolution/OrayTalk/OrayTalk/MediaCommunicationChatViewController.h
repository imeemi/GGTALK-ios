//
//  MediaCommunicationChatViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/3/31.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkLoginUtility.h"
#import "OrayTalkBaseViewController.h"
NS_ASSUME_NONNULL_BEGIN

@interface MediaCommunicationChatViewController : UIViewController<IFriendChatForm>

-(id)initWithTargetUnit:(NSString*)targetUnitId;
-(void)requestAudio;
-(void)requestVideo;
@property(copy, readonly)NSString* targetUnitID;
@property(strong, nonatomic)UIViewController* ownerVC;
@end

NS_ASSUME_NONNULL_END
