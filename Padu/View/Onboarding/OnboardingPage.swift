//
//  OnboardingPage.swift
//  Padu
//
//  Created by Feivel Qutby on 02/12/26.
//

import Foundation

struct OnboardingPage: Identifiable {
    enum Hero {
        case phoneMockup
        // Gambar selebar layar yang diexport mulai dari tepi atas frame
        case image(String)
    }

    let id: Int
    let hero: Hero
    // Judul dipecah tiga supaya bagian tengahnya bisa diwarnai hijau
    let titleStart: String
    let titleHighlight: String
    let titleEnd: String
    let description: String

    static let all: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            hero: .phoneMockup,
            titleStart: "Record money,\n",
            titleHighlight: "together",
            titleEnd: ".",
            description: "Share a payment from your bank app. Padu saves it for both of you."
        ),
        OnboardingPage(
            id: 1,
            hero: .image("hero1"),
            titleStart: "Know what each ",
            titleHighlight: "receipt",
            titleEnd: "\nwas for.",
            description: "Confirm the amount and payee, pick a category and add a note."
        ),
        OnboardingPage(
            id: 2,
            hero: .image("hero2"),
            titleStart: "Review the month, ",
            titleHighlight: "side\nby side",
            titleEnd: ".",
            description: "Agree on a recap date and see every expense in one place."
        )
    ]
}
