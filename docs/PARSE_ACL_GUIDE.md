# Parse ACL & Security Configuration

## Overview

Parse Server uses Access Control Lists (ACLs) instead of Firestore rules. ACLs are more object-level than collection-level.

## Setting ACLs in Flutter

### Example 1: Public Read, Owner Write

```dart
// Create a user profile (public readable, owner writable)
final user = ParseObject('User');
user.set('displayName', 'John Doe');
user.set('bio', 'I love streaming!');

final acl = ParseACL();
acl.setPublicReadAccess(true);   // Everyone can read
acl.setWriteAccess(userId, true); // Only owner can write

user.set('ACL', acl);
await user.save();
```

### Example 2: Private (Owner Only)

```dart
// Create a private wallet record
final wallet = ParseObject('Wallet');
wallet.set('userId', userId);
wallet.set('balance', 1000);

final acl = ParseACL(ownerId: userId);
// By default, only the owner can read/write

wallet.set('ACL', acl);
await wallet.save();
```

### Example 3: Public Write (Leaderboard)

```dart
// Anyone can submit to leaderboard (but owner data is private)
final leaderboardEntry = ParseObject('LeaderboardEntry');
leaderboardEntry.set('userId', userId);
leaderboardEntry.set('score', 5000);

final acl = ParseACL();
acl.setPublicWriteAccess(true);  // Anyone can write
acl.setPublicReadAccess(true);   // Anyone can read

leaderboardEntry.set('ACL', acl);
await leaderboardEntry.save();
```

### Example 4: Role-Based Access

```dart
// Admin-only moderation records
final report = ParseObject('ModerationReport');
report.set('userId', reportedUserId);
report.set('reason', 'Inappropriate content');

final acl = ParseACL();
acl.setPublicReadAccess(false);

// Grant access to "moderator" role
acl.setRoleReadAccess('moderator', true);
acl.setRoleWriteAccess('moderator', true);

report.set('ACL', acl);
await report.save();
```

### Example 5: Sharing Data (Multiple Users)

```dart
// Share live stream with multiple users
final live = ParseObject('Live');
live.set('title', 'Gaming Marathon');

final acl = ParseACL(ownerId: hostId);
acl.setReadAccess(moderatorId, true);
acl.setReadAccess(producerId, true);

live.set('ACL', acl);
await live.save();
```

## Class-Level ACL Configuration

For default class ACLs, configure in Parse dashboard:

1. Go to **Data** → **Your Class**
2. Click **⚙️ Settings**
3. Set **Default ACL** for new objects

### Recommended ACL Configuration by Class

| Class | Public Read | Public Write | Notes |
|-------|------------|-------------|-------|
| `User` | ✓ | ✗ | Profiles visible, self-edit only |
| `Live` | ✓ | ✗ | Public viewing, host edits only |
| `Post` | ✓ | ✗ | Public feed, author edits |
| `Gift` | ✓ | ✗ | Catalog read-only (admin updated) |
| `Message` | ✗ | ✗ | Private per recipient |
| `Wallet` | ✗ | ✗ | User-private financial data |
| `ModerationReport` | ✗ | ✗ | Admin/Moderator only |
| `Notification` | ✗ | ✗ | User-private notifications |
| `GiftTransaction` | ✗ | ✗ | Private transaction records |

## Cloud Code ACL Management

When Cloud Functions create objects, ensure proper ACL:

```javascript
// Cloud Code: sendGift function
Parse.Cloud.define('sendGift', async (request) => {
  // ... gift transaction logic ...

  // Log transaction with proper ACL
  const transaction = new Parse.Object('GiftTransaction');
  transaction.set('senderId', senderId);
  transaction.set('receiverId', receiverId);
  transaction.set('coins', coinCost);

  // Make readable by both sender and receiver
  const acl = new Parse.ACL();
  acl.setReadAccess(senderId, true);
  acl.setReadAccess(receiverId, true);
  transaction.setACL(acl);

  await transaction.save(null, { useMasterKey: true });
  
  return { success: true, transactionId: transaction.id };
});
```

## Common Security Patterns

### Pattern 1: Collaborative Document

```dart
// Multiple users can edit (e.g., co-hosted live stream)
final stream = ParseObject('Live');
stream.set('title', 'Collaboration Session');

final acl = ParseACL(ownerId: hostId);
acl.setReadAccess(coHostId, true);
acl.setWriteAccess(coHostId, true);
acl.setReadAccess(producerId, true);

stream.set('ACL', acl);
await stream.save();
```

### Pattern 2: Public Feed with Private Messages

```dart
// Post is public
final post = ParseObject('Post');
post.set('content', 'Hello world!');
post.set('ACL', ParseACL()..setPublicReadAccess(true));
await post.save();

// But comments/messages are private per conversation
final message = ParseObject('Message');
message.set('postId', post.id);
message.set('text', 'Nice post!');

final acl = ParseACL(ownerId: userId);
acl.setReadAccess(postAuthorId, true);
message.set('ACL', acl);
await message.save();
```

### Pattern 3: Immutable Audit Logs

```dart
// Cloud Code creates audit logs that only admins can read
const auditLog = new Parse.Object('AuditLog');
auditLog.set('action', 'user_banned');
auditLog.set('targetUserId', userId);
auditLog.set('reason', 'Harassing other users');

const acl = new Parse.ACL();
acl.setRoleReadAccess('admin', true);
acl.setRoleReadAccess('moderator', true);
// No write access after creation - prevents tampering
auditLog.setACL(acl);

await auditLog.save(null, { useMasterKey: true });
```

## Querying with ACL

Parse automatically filters results based on the current user's ACL permissions:

```dart
// Only returns objects the current user can read
final query = ParseQuery('Post');
query.whereEqualTo('status', 'published');
final posts = await query.find();

// Behind the scenes, Parse filters:
// 1. Public objects (ACL has public read)
// 2. Objects owned by current user
// 3. Objects where user has explicit read access
```

## Migrating from Firestore Rules to Parse ACLs

### Firestore Rule

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Public posts - read by all, write by owner
    match /posts/{postId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.authorId;
    }
    
    // Moderators only
    match /reports/{reportId} {
      allow read, write: if request.auth.token.moderator == true;
    }
  }
}
```

### Parse Equivalent

```dart
// User profile - owner only
final user = ParseObject('User')..objectId = userId;
final userAcl = ParseACL(ownerId: userId);
user.set('ACL', userAcl);
await user.save();

// Public post - owner edits, public reads
final post = ParseObject('Post');
post.set('authorId', userId);
final postAcl = ParseACL(ownerId: userId);
postAcl.setPublicReadAccess(true);
post.set('ACL', postAcl);
await post.save();

// Moderator report - moderators only
final report = ParseObject('Report');
final reportAcl = ParseACL();
reportAcl.setRoleReadAccess('moderator', true);
reportAcl.setRoleWriteAccess('moderator', true);
report.set('ACL', reportAcl);
await report.save();
```

## Testing ACLs

```dart
test('User cannot read other user wallet', () async {
  // User A creates wallet
  final wallet = ParseObject('Wallet');
  wallet.set('userId', 'userA');
  wallet.set('balance', 1000);
  final acl = ParseACL(ownerId: 'userA');
  wallet.set('ACL', acl);
  await wallet.save();

  // Switch to User B context
  await ParseUser.logOut();
  await ParseUser.login('userB', 'password');

  // User B tries to read wallet
  final query = ParseQuery('Wallet')
    ..whereEqualTo('userId', 'userA');
  final results = await query.find();

  // Should be empty due to ACL
  expect(results, isEmpty);
});
```

## Best Practices

1. **Always set ACLs** - Never leave objects with default (owner only) ACL if public access is needed
2. **Minimum permissions** - Grant only necessary read/write access
3. **Use roles** - Group permissions with roles instead of adding individual users
4. **Audit regularly** - Monitor who has access to sensitive data
5. **Test ACLs** - Include ACL testing in unit tests
6. **Use Master Key sparingly** - Only in Cloud Code, never expose to client

## Common Mistakes

❌ **Mistake**: Forgot to set ACL on public content
```dart
final post = ParseObject('Post');
post.set('content', 'Hello');
await post.save(); // Only owner can read!
```

✅ **Correct**:
```dart
final post = ParseObject('Post');
post.set('content', 'Hello');
final acl = ParseACL();
acl.setPublicReadAccess(true);
post.set('ACL', acl);
await post.save();
```

---

**Learn More**:
- [Parse ACL Documentation](https://docs.parseplatform.org/guide/#security)
- [Back4App ACL Guide](https://www.back4app.com/docs/get-started/understand-parse-acl)
