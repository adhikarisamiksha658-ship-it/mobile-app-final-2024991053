# 🍽️ Sajilo Recipes

## About My Project

Sajilo Recipes is a Flutter mobile application that I developed for my Mobile App Design final project.

The main purpose of this application is to help users find and explore different recipes easily. Users can browse meals by category, search for their favorite meals, view recipe details, and save recipes they like to their favorites.

The application uses **TheMealDB API** to get recipe information, including meal names, images, ingredients, cooking instructions, and food categories.

I developed this project to practice and improve my Flutter development skills, especially working with widgets, navigation, API integration, JSON data, and local data storage.

## Student Information

- **Name:** Adhikari Samiksha
- **Student ID:** 2024991053
- **Course:** Mobile App Design (Flutter)
- **Semester:** 2026-2

## Technologies Used

- Flutter
- Dart
- TheMealDB API
- HTTP package
- Shared Preferences

## Main Features

1. **Home Screen:** Displays different meal categories with their images and names.
2. **Meal List:** Shows meals belonging to the selected category.
3. **Meal Details:** Displays the meal image, name, category, country, ingredients, measurements, and cooking instructions.
4. **Search:** Allows users to search for meals by name.
5. **Favorites:** Users can add or remove meals from their favorites.
6. **Local Storage:** Favorite meals are saved on the device using Shared Preferences, so they remain available after closing and reopening the application.
7. **API Integration:** Fetches recipe and category information from TheMealDB API.

## Project Structure

```text
lib/
├── main.dart
├── models/
│   ├── category.dart
│   └── meal.dart
├── services/
│   ├── meal_api.dart
│   └── favorites_storage.dart
└── screens/
    ├── home_screen.dart
    ├── meal_list_screen.dart
    ├── meal_detail_screen.dart
    ├── search_screen.dart
    └── favorites_screen.dart
```

## How to Run the Project

1. Clone or download this repository.
2. Open the project folder in VS Code or Android Studio.
3. Open the terminal in the project directory.
4. Run the following command:

```bash
flutter pub get
```

5. Start an Android or iOS emulator, or connect a device.
6. Run the application:

```bash
flutter run
```

An internet connection is required to load recipe information from TheMealDB API.

## Flutter Version

Add the version shown by running `flutter --version` in your terminal.

## Screenshots

Screenshots of the application will be added here.

## What I Learned

While developing this project, I learned how to organize a Flutter application into different files and folders, create model classes, connect an application to an online API, and display information from JSON data.

I also practiced using StatefulWidget, setState, navigation between screens, and Shared Preferences to save favorite meals locally.

This project helped me understand how different Flutter concepts work together to create a useful mobile application.

## Data Source

Recipe information is provided by [TheMealDB](https://www.themealdb.com/).
