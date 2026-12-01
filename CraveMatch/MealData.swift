// MealData.swift
// The 18 meals CraveMatch can recommend.

import Foundation

enum MealData {
    static let meals: [Meal] = [
        Meal(name: "Mac and Cheese", icon: "fork.knife",
             summary: "Pasta baked in a rich, creamy cheese sauce.",
             flavors: [.savory], textures: [.creamy],
             temperature: .hot, heartiness: .hearty,
             ingredients: ["pasta", "cheese"]),

        Meal(name: "Margherita Pizza", icon: "triangle.fill",
             summary: "Chewy crust topped with tomato, cheese and fresh basil.",
             flavors: [.savory, .tangy], textures: [.chewy],
             temperature: .hot, heartiness: .medium,
             ingredients: ["cheese", "tomato", "basil"]),

        Meal(name: "Fried Chicken Sandwich", icon: "takeoutbag.and.cup.and.straw.fill",
             summary: "Crispy seasoned chicken and pickles on a toasted bun.",
             flavors: [.savory, .spicy], textures: [.crunchy],
             temperature: .hot, heartiness: .hearty,
             ingredients: ["chicken", "bread", "pickles"]),

        Meal(name: "Chicken Noodle Soup", icon: "cup.and.saucer.fill",
             summary: "Tender chicken, noodles and carrots in a warm broth.",
             flavors: [.savory], textures: [.tender],
             temperature: .hot, heartiness: .light,
             ingredients: ["chicken", "noodles", "carrots"]),

        Meal(name: "Spicy Ramen", icon: "flame.fill",
             summary: "Springy noodles, pork and egg in a spicy broth.",
             flavors: [.spicy], textures: [.chewy, .tender],
             temperature: .hot, heartiness: .hearty,
             ingredients: ["noodles", "egg", "pork"]),

        Meal(name: "Thai Green Curry", icon: "leaf.fill",
             summary: "Chicken in a spicy coconut curry, served with rice.",
             flavors: [.spicy], textures: [.creamy, .tender],
             temperature: .hot, heartiness: .medium,
             ingredients: ["chicken", "coconut", "rice"]),

        Meal(name: "Crunchy Beef Tacos", icon: "takeoutbag.and.cup.and.straw.fill",
             summary: "Crisp tortilla shells filled with seasoned beef and cheese.",
             flavors: [.savory, .spicy], textures: [.crunchy],
             temperature: .hot, heartiness: .medium,
             ingredients: ["beef", "cheese", "tortilla"]),

        Meal(name: "Sweet and Sour Chicken", icon: "fork.knife",
             summary: "Crispy chicken and pineapple in a sweet, tangy sauce.",
             flavors: [.sweet, .tangy], textures: [.crunchy, .tender],
             temperature: .hot, heartiness: .hearty,
             ingredients: ["chicken", "pineapple", "rice"]),

        Meal(name: "Teriyaki Salmon Bowl", icon: "fish.fill",
             summary: "Glazed salmon and broccoli over warm rice.",
             flavors: [.sweet, .savory], textures: [.tender],
             temperature: .hot, heartiness: .medium,
             ingredients: ["salmon", "rice", "broccoli"]),

        Meal(name: "Blueberry Pancakes", icon: "sun.max.fill",
             summary: "Soft pancakes with blueberries, butter and syrup.",
             flavors: [.sweet], textures: [.tender, .chewy],
             temperature: .hot, heartiness: .hearty,
             ingredients: ["blueberries", "butter", "syrup"]),

        Meal(name: "Tomato Soup", icon: "cup.and.saucer.fill",
             summary: "Smooth tomato soup finished with cream and basil.",
             flavors: [.tangy, .savory], textures: [.creamy],
             temperature: .hot, heartiness: .light,
             ingredients: ["tomato", "cream", "basil"]),

        Meal(name: "Spicy Tuna Roll", icon: "fish.fill",
             summary: "Spicy tuna and rice rolled in seaweed.",
             flavors: [.spicy], textures: [.chewy, .tender],
             temperature: .cold, heartiness: .light,
             ingredients: ["tuna", "rice", "seaweed"]),

        Meal(name: "Cold Sesame Noodles", icon: "snowflake",
             summary: "Chilled noodles in a creamy, spicy sesame sauce.",
             flavors: [.savory, .spicy], textures: [.chewy, .creamy],
             temperature: .cold, heartiness: .medium,
             ingredients: ["noodles", "sesame", "cucumber"]),

        Meal(name: "Greek Salad", icon: "leaf.fill",
             summary: "Crisp cucumber, tomato and feta in a tangy dressing.",
             flavors: [.tangy, .savory], textures: [.crunchy],
             temperature: .cold, heartiness: .light,
             ingredients: ["cucumber", "tomato", "feta cheese"]),

        Meal(name: "Shrimp Ceviche", icon: "fish.fill",
             summary: "Chilled shrimp with lime, avocado and a little heat.",
             flavors: [.tangy, .spicy], textures: [.tender],
             temperature: .cold, heartiness: .light,
             ingredients: ["shrimp", "lime", "avocado"]),

        Meal(name: "Berry Yogurt Parfait", icon: "heart.fill",
             summary: "Layers of yogurt, berries and crunchy granola.",
             flavors: [.sweet, .tangy], textures: [.creamy, .crunchy],
             temperature: .cold, heartiness: .light,
             ingredients: ["yogurt", "berries", "granola"]),

        Meal(name: "Acai Bowl", icon: "heart.fill",
             summary: "Thick blended acai topped with banana and granola.",
             flavors: [.sweet], textures: [.creamy, .crunchy],
             temperature: .cold, heartiness: .medium,
             ingredients: ["acai", "banana", "granola"]),

        Meal(name: "Italian Sub", icon: "takeoutbag.and.cup.and.straw.fill",
             summary: "Ham, cheese and a tangy dressing on a chewy roll.",
             flavors: [.savory, .tangy], textures: [.chewy],
             temperature: .cold, heartiness: .hearty,
             ingredients: ["ham", "cheese", "bread"])
    ]
}
