# crypto_portfolio

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.




Crypto Portfolio App

A Flutter application that allows users to track, manage, and monitor their cryptocurrency assets in real-time. Users can browse a list of coins, view live prices, add coins to their portfolio, and track their total portfolio value.

Features

Splash Screen

Animated splash screen with app logo and name.

Dark-themed crypto look.

Automatically navigates to the Listings screen after a few seconds.

Listings Screen

Displays a paginated list of cryptocurrencies with name, symbol, and price.

Infinite scroll to load more coins.

Pull-to-refresh functionality.

Floating button to navigate to Portfolio Screen.

Dark-themed card design for a modern crypto feel.

Portfolio Screen

Shows the total portfolio value at the top.

Lists all user-added assets with coin name, symbol, quantity, price, and total value.

Supports removing assets via swipe-to-delete.

Pull-to-refresh to fetch latest prices.

Floating button to navigate to Add Asset Screen.

Add Asset Screen

Users can search and select a coin from the full list.

Enter the quantity owned.

Validates duplicate coins and prevents adding the same coin twice.

Dark-themed input fields and buttons for consistency.

Price Fetching

Prices are fetched using the CoinGecko API.

Displays live USD prices.

Handles API errors and rate limits gracefully.

App Flow

Launch

User opens the app → Splash Screen appears with animated logo.

After 3 seconds, the app navigates to the Listings Screen.

Listings Screen

Fetches a list of cryptocurrencies from CoinGecko.

Displays coin symbol, name, and price.

Users can scroll down to load more coins.

Refresh button or pull-to-refresh to update prices.

Floating button → navigates to Portfolio Screen.

Portfolio Screen

Displays total portfolio value at the top.

Lists all added assets with their quantity, price, and total value.

Users can remove assets by swiping left on an asset card.

Refresh to update live prices.

Floating button → navigates to Add Asset Screen.

Add Asset Screen

Users search for a coin by name or symbol.

Select a coin from the suggestions.

Enter the quantity they own.

Tap Save Asset → adds the coin to the portfolio.

Prevents duplicates and shows error messages if the coin already exists.

Data Management

ListingsController manages fetching coins and prices.

PortfolioController manages user’s portfolio assets and prices.

Uses GetX for state management.

Navigation

Simple navigation between Listings Screen, Portfolio Screen, and Add Asset Screen using GetX or Navigator.