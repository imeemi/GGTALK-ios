//
//  SimpleFont.h
//  ESFramework
//
//  Created by Lawrence Zhang on 21/11/2017.
//  Copyright © 2017 Oray. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum{
    Regular = 0,
    Bold = 1,
    Italic = 2,
    //underline不支持
    Underline = 4,
    //strikeout不支持
    Strikeout = 8
}FontStyle;

@interface SimpleFont : NSObject
@property(nonatomic, copy)NSString* fontFamily;
@property(nonatomic)FontStyle fontSytle;
@property(nonatomic)float size;
@end
