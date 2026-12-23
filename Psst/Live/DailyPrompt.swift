import Foundation

/// The daily doodle prompt (1.0.13, owner picks 1A 2A 3A, 22 Dec 2026): one small
/// thing to draw each day, the same for everyone, chosen by the phone's own
/// calendar day. A doodle drawn while today's prompt shows carries its number, and
/// the other person's polaroid reads "from Mia · your breakfast". No reminder push (3A).
struct DailyPrompt: Equatable, Identifiable {
    /// Its place in `all`. It travels to the other phone, so the list only ever grows
    /// at the end: never reorder or remove a prompt.
    let number: Int
    /// "Draw your breakfast": on home's TODAY strip and in the empty doodle pad.
    let text: String
    /// "your breakfast": under the polaroid, after "from Mia · ".
    let caption: String

    var id: Int { number }

    /// Day 0. Any fixed day works; it only has to be the same on every phone.
    static let epoch = DateComponents(year: 2026, month: 1, day: 1)
    /// Today's prompt answered on this phone (to anyone): the day number, see `day(for:timeZone:)`.
    static let answeredKey = "psst.prompt.answeredDay"

    /// Days since `epoch` on the phone's own calendar day: midnight to midnight in its
    /// time zone, Gregorian whatever calendar it shows, so everyone counts the same days.
    static func day(for date: Date, timeZone: TimeZone = .current) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        guard let start = calendar.date(from: epoch) else { return 0 }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: start),
                                       to: calendar.startOfDay(for: date)).day ?? 0
    }

    /// The prompt for a day: the same for everyone on the same calendar day.
    static func number(for date: Date, timeZone: TimeZone = .current) -> Int {
        let count = all.count
        return ((day(for: date, timeZone: timeZone) % count) + count) % count
    }

    static func today(_ date: Date = Date(), timeZone: TimeZone = .current) -> DailyPrompt {
        all[number(for: date, timeZone: timeZone)]
    }

    /// The prompt a doodle carries; nil for none, or a number this version doesn't know.
    static func numbered(_ number: Int?) -> DailyPrompt? {
        guard let number, all.indices.contains(number) else { return nil }
        return all[number]
    }

    /// Whether today's prompt was answered on this phone.
    static func isAnswered(on date: Date, timeZone: TimeZone = .current, defaults: UserDefaults) -> Bool {
        (defaults.object(forKey: answeredKey) as? Int) == day(for: date, timeZone: timeZone)
    }

    static func markAnswered(on date: Date, timeZone: TimeZone = .current, defaults: UserDefaults) {
        defaults.set(day(for: date, timeZone: timeZone), forKey: answeredKey)
    }

    /// Things anyone can draw in a few strokes. Kind, never about how anyone looks
    /// and never asking where someone is.
    static let all: [DailyPrompt] = [
        DailyPrompt(number: 0, text: String(localized: "Draw your breakfast"), caption: String(localized: "your breakfast")),
        DailyPrompt(number: 1, text: String(localized: "Draw how today feels"), caption: String(localized: "how today feels")),
        DailyPrompt(number: 2, text: String(localized: "Draw what's on your desk"), caption: String(localized: "what's on your desk")),
        DailyPrompt(number: 3, text: String(localized: "Draw the view from your window"), caption: String(localized: "the view from your window")),
        DailyPrompt(number: 4, text: String(localized: "Draw the weather right now"), caption: String(localized: "the weather right now")),
        DailyPrompt(number: 5, text: String(localized: "Draw your favourite snack"), caption: String(localized: "your favourite snack")),
        DailyPrompt(number: 6, text: String(localized: "Draw something that made you smile"), caption: String(localized: "something that made you smile")),
        DailyPrompt(number: 7, text: String(localized: "Draw your lunch"), caption: String(localized: "your lunch")),
        DailyPrompt(number: 8, text: String(localized: "Draw your dinner"), caption: String(localized: "your dinner")),
        DailyPrompt(number: 9, text: String(localized: "Draw your drink right now"), caption: String(localized: "your drink right now")),
        DailyPrompt(number: 10, text: String(localized: "Draw the song in your head"), caption: String(localized: "the song in your head")),
        DailyPrompt(number: 11, text: String(localized: "Draw your mood as a cloud"), caption: String(localized: "your mood as a cloud")),
        DailyPrompt(number: 12, text: String(localized: "Draw something green"), caption: String(localized: "something green")),
        DailyPrompt(number: 13, text: String(localized: "Draw something round"), caption: String(localized: "something round")),
        DailyPrompt(number: 14, text: String(localized: "Draw your favourite animal"), caption: String(localized: "your favourite animal")),
        DailyPrompt(number: 15, text: String(localized: "Draw a plant near you"), caption: String(localized: "a plant near you")),
        DailyPrompt(number: 16, text: String(localized: "Draw something you can hear"), caption: String(localized: "something you can hear")),
        DailyPrompt(number: 17, text: String(localized: "Draw your dream holiday"), caption: String(localized: "your dream holiday")),
        DailyPrompt(number: 18, text: String(localized: "Draw a place you miss"), caption: String(localized: "a place you miss")),
        DailyPrompt(number: 19, text: String(localized: "Draw your weekend plan"), caption: String(localized: "your weekend plan")),
        DailyPrompt(number: 20, text: String(localized: "Draw something you're grateful for"), caption: String(localized: "something you're grateful for")),
        DailyPrompt(number: 21, text: String(localized: "Draw the last thing you bought"), caption: String(localized: "the last thing you bought")),
        DailyPrompt(number: 22, text: String(localized: "Draw your favourite fruit"), caption: String(localized: "your favourite fruit")),
        DailyPrompt(number: 23, text: String(localized: "Draw a tiny monster"), caption: String(localized: "a tiny monster")),
        DailyPrompt(number: 24, text: String(localized: "Draw a robot"), caption: String(localized: "a robot")),
        DailyPrompt(number: 25, text: String(localized: "Draw a silly cat"), caption: String(localized: "a silly cat")),
        DailyPrompt(number: 26, text: String(localized: "Draw a happy dog"), caption: String(localized: "a happy dog")),
        DailyPrompt(number: 27, text: String(localized: "Draw the sky right now"), caption: String(localized: "the sky right now")),
        DailyPrompt(number: 28, text: String(localized: "Draw the moon"), caption: String(localized: "the moon")),
        DailyPrompt(number: 29, text: String(localized: "Draw your favourite dessert"), caption: String(localized: "your favourite dessert")),
        DailyPrompt(number: 30, text: String(localized: "Draw a house for a snail"), caption: String(localized: "a house for a snail")),
        DailyPrompt(number: 31, text: String(localized: "Draw a hat for a frog"), caption: String(localized: "a hat for a frog")),
        DailyPrompt(number: 32, text: String(localized: "Draw your superpower"), caption: String(localized: "your superpower")),
        DailyPrompt(number: 33, text: String(localized: "Draw what you'd cook for me"), caption: String(localized: "what you'd cook for me")),
        DailyPrompt(number: 34, text: String(localized: "Draw a gift for me"), caption: String(localized: "a gift for me")),
        DailyPrompt(number: 35, text: String(localized: "Draw us as two shapes"), caption: String(localized: "us as two shapes")),
        DailyPrompt(number: 36, text: String(localized: "Draw an underwater friend"), caption: String(localized: "an underwater friend")),
        DailyPrompt(number: 37, text: String(localized: "Draw your happy place"), caption: String(localized: "your happy place")),
        DailyPrompt(number: 38, text: String(localized: "Draw something cosy"), caption: String(localized: "something cosy")),
        DailyPrompt(number: 39, text: String(localized: "Draw a flower"), caption: String(localized: "a flower")),
        DailyPrompt(number: 40, text: String(localized: "Draw a tree"), caption: String(localized: "a tree")),
        DailyPrompt(number: 41, text: String(localized: "Draw something in your bag"), caption: String(localized: "something in your bag")),
        DailyPrompt(number: 42, text: String(localized: "Draw your favourite mug"), caption: String(localized: "your favourite mug")),
        DailyPrompt(number: 43, text: String(localized: "Draw the best sandwich"), caption: String(localized: "the best sandwich")),
        DailyPrompt(number: 44, text: String(localized: "Draw your perfect pizza"), caption: String(localized: "your perfect pizza")),
        DailyPrompt(number: 45, text: String(localized: "Draw your morning in one line"), caption: String(localized: "your morning in one line")),
        DailyPrompt(number: 46, text: String(localized: "Draw your evening"), caption: String(localized: "your evening")),
        DailyPrompt(number: 47, text: String(localized: "Draw a dream you had"), caption: String(localized: "a dream you had")),
        DailyPrompt(number: 48, text: String(localized: "Draw a rainy day"), caption: String(localized: "a rainy day")),
        DailyPrompt(number: 49, text: String(localized: "Draw a sunny day"), caption: String(localized: "a sunny day")),
        DailyPrompt(number: 50, text: String(localized: "Draw a snowman"), caption: String(localized: "a snowman")),
        DailyPrompt(number: 51, text: String(localized: "Draw a party"), caption: String(localized: "a party")),
        DailyPrompt(number: 52, text: String(localized: "Draw a rocket"), caption: String(localized: "a rocket")),
        DailyPrompt(number: 53, text: String(localized: "Draw an alien saying hi"), caption: String(localized: "an alien saying hi")),
        DailyPrompt(number: 54, text: String(localized: "Draw today's to-do list"), caption: String(localized: "today's to-do list")),
        DailyPrompt(number: 55, text: String(localized: "Draw something that smells nice"), caption: String(localized: "something that smells nice")),
        DailyPrompt(number: 56, text: String(localized: "Draw your favourite game"), caption: String(localized: "your favourite game")),
        DailyPrompt(number: 57, text: String(localized: "Draw a book you like"), caption: String(localized: "a book you like")),
        DailyPrompt(number: 58, text: String(localized: "Draw the best part of today"), caption: String(localized: "the best part of today")),
        DailyPrompt(number: 59, text: String(localized: "Draw a little thank-you"), caption: String(localized: "a little thank-you")),
    ]
}
