//
//  OrayParameter.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/20.
//

import Foundation
public class OrayParameter_Swift<Type1, Type2> {
    public var arg1: Type1?
    public var arg2: Type2?
    
    public init(t1: Type1, t2: Type2) {
        self.arg1 = t1
        self.arg2 = t2
    }
}

public class OrayParameter3_Swift<Type1, Type2, Type3> {
    public var arg1: Type1?
    public var arg2: Type2?
    public var arg3: Type3?
    
    public init(t1: Type1, t2: Type2, t3: Type3) {
        self.arg1 = t1
        self.arg2 = t2
        self.arg3 = t3
    }
}

public class OrayParameter4_Swift<Type1, Type2, Type3, Type4> {
    public var arg1: Type1?
    public var arg2: Type2?
    public var arg3: Type3?
    public var arg4: Type4?
    
    public init(t1: Type1, t2: Type2, t3: Type3, t4: Type4) {
        self.arg1 = t1
        self.arg2 = t2
        self.arg3 = t3
        self.arg4 = t4
    }
}
