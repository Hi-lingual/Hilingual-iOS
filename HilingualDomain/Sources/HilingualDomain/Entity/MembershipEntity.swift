//
//  MembershipEntity.swift
//  HilingualDomain
//
//  Created by 신혜연 on 12/27/26.
//

public enum MembershipPlan: Equatable {
    case annual
    case monthly
}

public enum MembershipStatus: Equatable {
    case free
    case subscribed(plan: MembershipPlan)
}
