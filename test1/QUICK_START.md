# Quick Start Guide

## Installation & First Run

### 1. Prerequisites Check
Ensure you have Flutter installed:
```bash
flutter doctor
```

### 2. Get Dependencies
```bash
cd test1
flutter pub get
```

### 3. Run the App
```bash
flutter run
```

## First Time Login

### Owner Account
- **Email**: `owner@company.com` (or any email containing "owner")
- **Password**: `anything` (any password works in demo mode)

### Staff Account  
- **Email**: `staff@company.com` (or any email NOT containing "owner")
- **Password**: `anything` (any password works in demo mode)

## Quick Tour

### 1. Dashboard (First Screen After Login)
- Type a question in the text field
- Or tap a suggested question chip
- View the answer in the blue answer card
- Check quick stats at the bottom

### 2. Add Your First Order
1. Open the drawer menu (tap ☰ icon)
2. Select "Orders"
3. Tap the + button
4. Fill in:
   - Customer Name: "John Doe"
   - Product Name: "Steel Pipes"
   - Quantity: 100
   - Price per Unit: 25.50
   - Status: Pending
5. Tap "Add Order"

### 3. Add Stock
1. Open drawer menu
2. Select "Stock"
3. Tap + button
4. Fill in:
   - Product Name: "Steel Pipes"
   - Quantity: 500
   - Unit: units
5. Tap "Add Stock"

### 4. Add Expense (Owner Only)
1. Open drawer menu
2. Select "Expenses"
3. Tap + button
4. Fill in:
   - Category: Operating
   - Description: "Monthly rent"
   - Amount: 5000
5. Tap "Add Expense"

### 5. Ask Questions on Dashboard
Now go back to Dashboard and ask:
- "What is my total revenue?" → Shows order totals
- "What are my total expenses?" → Shows expense totals
- "What is my profit?" → Shows revenue - expenses
- "How many orders do I have?" → Shows order count

## Key Features to Try

### Role-Based Access
1. Login as Staff account
2. Notice that "Expenses" is NOT in the menu
3. Only Owner can see expenses
4. Logout and login as Owner to access all features

### Offline Mode
- The app works completely offline
- All data is stored locally in SQLite
- Try airplane mode - everything still works!

### Data Persistence
- Close the app
- Reopen it
- Login again
- All your data is still there

## Common Actions

### Logout
- Tap the logout icon (top right in app bar)
- Returns to login screen

### Navigate Between Screens
- Use the drawer menu (☰ icon)
- Or use device back button

### View Different Data
- Orders: See all customer orders with totals
- Expenses: Track business costs (Owner only)
- Stock: Monitor inventory levels

## Tips

1. **Ask questions naturally** - The dashboard understands simple English
2. **Check the answer card** - Appears in blue after asking a question
3. **Use suggested questions** - Quick way to get common insights
4. **Scroll through lists** - Newest items appear first
5. **Watch the quick stats** - Updated in real-time

## Troubleshooting

### App won't start?
```bash
flutter clean
flutter pub get
flutter run
```

### Build errors?
```bash
flutter doctor
# Fix any issues shown
```

### Want to reset all data?
```bash
flutter clean
# Then reinstall the app
```

## What to Do Next

1. **Add more test data** - Create several orders, expenses, and stock items
2. **Try the dashboard questions** - See how it calculates totals and profit
3. **Test role switching** - Login as Owner vs Staff
4. **Explore the UI** - Check out the forms and lists

## Need Help?

- Check [README.md](README.md) for full documentation
- See [DEVELOPMENT_GUIDE.md](DEVELOPMENT_GUIDE.md) for technical details
- Contact the development team

## Demo Data Suggestions

### Orders
- Customer: "ABC Manufacturing", Product: "Steel Beams", Qty: 50, Price: $100
- Customer: "XYZ Corp", Product: "Concrete Mix", Qty: 200, Price: $15
- Customer: "DEF Industries", Product: "Lumber", Qty: 150, Price: $8

### Expenses
- Category: Materials, Description: "Raw steel purchase", Amount: $2500
- Category: Utilities, Description: "Electricity bill", Amount: $800
- Category: Salaries, Description: "Monthly payroll", Amount: $15000

### Stock
- Product: "Steel Beams", Quantity: 500, Unit: units
- Product: "Concrete Mix", Quantity: 1000, Unit: kg
- Product: "Lumber", Quantity: 750, Unit: pieces

Enjoy exploring your Industrial Operations App!
