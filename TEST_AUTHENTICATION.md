# Authentication Testing Guide

## Fixes Applied

1. **Fixed Login API Call**: 
   - Backend expects `emailOrPhone` field, not separate `email` and `role`
   - Updated AuthService.login() to use correct API format
   - Added proper error handling and logging

2. **Updated Login Form**:
   - Changed form field to accept both email and phone
   - Updated validation to handle both formats
   - Better user feedback for validation errors

3. **Fixed Response Parsing**:
   - Backend login response format is different from registration
   - Login returns: `{accessToken, userId, role}`
   - Registration returns: `{token, user: {id, role, ...}}`

## Testing Steps

### 1. Test Registration Flow
1. Open the rider app
2. Tap "Sign Up"
3. Fill in form:
   - Name: `Test User New`
   - Email: `test.user.new@gmail.com`
   - Phone: `+14155552672` (use different number)
   - Password: `password123`
4. Tap Register
5. Should show success message
6. Should navigate to rider dashboard

### 2. Test Login Flow (New User)
1. If still logged in, logout
2. Go to login screen
3. Try login with phone: `+14155552672`
4. Password: `password123`
5. Should login successfully and go to dashboard

### 3. Test Login Flow (Existing User)
1. Logout if logged in
2. Go to login screen  
3. Try login with phone: `+14155552671`
4. Password: `password123`
5. Should login successfully

### 4. Test Email Login
1. Try login with email: `test.user.new@gmail.com`
2. Password: `password123`
3. Check if email login works

## Backend API Testing

### Working Phone Login
```bash
curl -X POST https://ahmed-taxi-app-backend-nest-js.onrender.com/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "emailOrPhone": "+14155552671",
    "password": "password123"
  }'
```

### Expected Success Response
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "userId": "0c3fdbda-a604-4263-954e-483baaedd596", 
  "role": "rider"
}
```

### Registration Test
```bash
curl -X POST https://ahmed-taxi-app-backend-nest-js.onrender.com/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User API",
    "email": "test.api@gmail.com",
    "phone": "+14155552673",
    "password": "password123",
    "role": "rider"
  }'
```

## Common Issues

1. **"User already exists"**: Use a different phone number
2. **"Invalid credentials"**: Ensure you're using the phone number, not email
3. **Validation errors**: Check phone format (+1 prefix for US numbers)

## Debug Information

The app now logs detailed information:
- Registration attempts with all field values
- API response status and body
- Login attempts with email/phone used
- Authentication flow progress

Check the Flutter console for these debug messages.
