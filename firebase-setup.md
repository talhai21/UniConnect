# Firebase Setup Guide for Laurier Connect

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter a project name (e.g., "laurier-connect")
4. Choose whether to enable Google Analytics (optional)
5. Click "Create project"

## Step 2: Enable Realtime Database

1. In your Firebase project, go to "Realtime Database" in the left sidebar
2. Click "Create database"
3. Choose a location (preferably close to your users)
4. Start in test mode (you can secure it later)
5. Click "Done"

## Step 3: Get Your Firebase Configuration

1. In your Firebase project, click the gear icon (⚙️) next to "Project Overview"
2. Select "Project settings"
3. Scroll down to "Your apps" section
4. Click the web icon (</>)
5. Register your app with a nickname (e.g., "Laurier Connect Web")
6. Copy the configuration object

## Step 4: Update Your HTML File

Replace the placeholder configuration in `index.html` with your actual Firebase config:

```javascript
const firebaseConfig = {
    apiKey: "your-actual-api-key",
    authDomain: "your-project-id.firebaseapp.com",
    databaseURL: "https://your-project-id-default-rtdb.firebaseio.com",
    projectId: "your-project-id",
    storageBucket: "your-project-id.appspot.com",
    messagingSenderId: "your-sender-id",
    appId: "your-app-id"
};
```

## Step 5: Set Up Database Rules (Optional but Recommended)

In your Realtime Database, go to the "Rules" tab and update the rules:

```json
{
  "rules": {
    "studySpaces": {
      ".read": true,
      ".write": "auth != null"
    }
  }
}
```

This allows anyone to read study space data but only authenticated users to write updates.

## Step 6: Test Your Setup

1. Open your `index.html` file in a browser
2. Open the browser's developer console (F12)
3. You should see Firebase connection messages
4. Try updating a study space status
5. Open the same page in another browser tab to see real-time updates

## Features Now Available

✅ **Real-time Updates**: All users see crowd status changes instantly
✅ **Anonymous Authentication**: Users are automatically signed in
✅ **Connection Status**: Visual indicator shows Firebase connection state
✅ **Timestamp Tracking**: Shows when each status was last updated
✅ **Persistent Data**: All data is stored in Firebase and persists between sessions

## Troubleshooting

### Connection Issues
- Check your Firebase configuration in the HTML file
- Ensure your database URL is correct
- Verify your project is in the correct region

### Permission Errors
- Check your database rules
- Ensure anonymous authentication is enabled in Firebase Auth

### Real-time Updates Not Working
- Check the browser console for errors
- Verify the Firebase SDK is loading correctly
- Ensure your database has the correct structure

## Database Structure

Your Firebase Realtime Database will have this structure:

```
studySpaces/
├── bricker-1/
│   ├── building: "Bricker Academic Building"
│   ├── name: "Second and Third Floor"
│   ├── location: "Second and Third Floor"
│   ├── hours: "7:00 AM - 11:00 PM"
│   ├── restrictions: "None"
│   ├── crowdStatus: "Empty"
│   ├── lastUpdated: [timestamp]
│   └── updatedBy: [user-id]
├── fncc-1/
│   └── ...
└── ...
```

## Security Considerations

For production use, consider:

1. **Enable Authentication**: Require users to sign in with email/password or Google
2. **Rate Limiting**: Prevent spam updates
3. **Data Validation**: Validate status updates on the server
4. **User Permissions**: Only allow certain users to update statuses
5. **Backup Strategy**: Regular backups of your database

## Next Steps

1. Deploy your app to a web server
2. Set up custom domain in Firebase
3. Add user authentication if needed
4. Implement additional features like user profiles
5. Add analytics to track usage

Your Laurier Connect app now has full real-time capabilities! 🎉 