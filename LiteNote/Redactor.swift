//
//  Redactor.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import Foundation

enum Redactor {
    static let rules: [(name: String, regex: NSRegularExpression, replacement: String)] = {
        let patterns: [(String, String, String)] = [
            ("OpenAI", #"sk-[A-Za-z0-9]{20,}"#, "sk-***REDACTED***"),
            ("AWS Access Key", #"\bAKIA[0-9A-Z]{16}\b"#, "AKIA***REDACTED***"),
            ("AWS Secret", #"[A-Za-z0-9/+=]{40}"#, "***REDACTED_SECRET***"),
            ("Bearer token", #"(?i)\bBearer\s+[A-Za-z0-9\._\-]{10,}\b"#, "Bearer ***REDACTED***"),
            ("ENV safelist", #"^((OPENAI_API_KEY|STRIPE_SECRET|AWS_SECRET_ACCESS_KEY|GITHUB_TOKEN|DATABASE_URL|REDIS_URL))\s*=\s*.+$"#, "$1=***REDACTED***")
        ]
        return patterns.map { (name, pat, repl) in
            (name, try! NSRegularExpression(pattern: pat, options: [.anchorsMatchLines]), repl)
        }
    }()

    static func redact(_ input: String) -> String {
        var s = input as NSString
        for rule in rules {
            let range = NSRange(location: 0, length: s.length)
            s = rule.regex.stringByReplacingMatches(in: s as String, options: [], range: range, withTemplate: rule.replacement) as NSString
        }
        return s as String
    }
}