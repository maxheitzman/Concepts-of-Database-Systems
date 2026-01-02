# Homework 3.2: MongoDB - CampusConnect Social Media Platform

**Course:** CS 4354 - Concepts of Database Systems  
**Author:** Max Heitzman  
**Assignment:** Homework 3.2 - MongoDB NoSQL Database

## 📋 Overview

This assignment implements a **MongoDB NoSQL database** for "CampusConnect," a social media platform for university students. The database stores users, posts, and reactions using MongoDB's document-oriented data model.

## 🎯 Learning Objectives

- Understand NoSQL document database concepts
- Design and implement MongoDB collections
- Work with nested documents and arrays
- Perform CRUD operations in MongoDB
- Use MongoDB array update operators ($addToSet, $pull, $push)
- Import data from CSV files
- Query nested fields and arrays

## 📁 Project Structure

```
HW 3.2/
├── README.md
├── Homework 3-2.pdf          # Assignment instructions
├── reactions.csv            # Reactions data for import
└── submission/
    ├── mongodb_commands.js   # All MongoDB commands
    ├── ER_diagram.png        # Entity-Relationship diagram
    ├── users.png             # Users collection visualization
    ├── posts.png             # Posts collection visualization
    ├── reactions.png         # Reactions collection visualization
    ├── querya.png - queryi.png  # Query result screenshots
    ├── reactions.csv         # Reactions data
    └── Task 7(ii).docx       # Additional documentation
```

## 🗄️ Database Schema

### Database: `campusconnect`

### Collection: `users`
Document structure:
```javascript
{
  _id: String,              // User ID (e.g., 'u:jada')
  name: String,
  email: String,
  age: Number,              // Optional
  majors: [String],         // Array of majors
  minors: [String],         // Array of minors (optional)
  profile: {                // Nested document
    city: String,
    year: String            // Optional (e.g., 'Senior', 'Graduate')
  },
  interests: [String],       // Array of interests
  languages: [String],      // Optional array
  verified: Boolean,        // Optional
  social: {                 // Optional nested document
    instagram: String
  }
}
```

### Collection: `posts`
Document structure:
```javascript
{
  _id: String,              // Post ID (e.g., 'p:001')
  authorId: String,         // Reference to user _id
  body: String,
  tags: [String],           // Array of tags
  createdAt: ISODate,
  location: {               // Optional nested document
    place: String,
    room: String
  },
  comments: [              // Array of nested documents
    {
      userId: String,
      text: String,
      at: ISODate
    }
  ]
}
```

### Collection: `reactions`
Document structure:
```javascript
{
  _id: ObjectId,            // Auto-generated
  reactionId: String,        // e.g., 'r1'
  userId: String,           // Reference to user _id
  postId: String,           // Reference to post _id
  type: String,             // 'like', 'clap', 'bookmark', 'question'
  at: ISODate
}
```

## 🔧 Implementation Tasks

### Task 2: Create Database and Collections
```javascript
use campusconnect
db.createCollection('users')
db.createCollection('posts')
db.createCollection('reactions')
```

### Task 3: Insert User Documents
Inserted 4 user documents with varying structures:
- **u:jada**: Complete profile with majors, interests, verified status
- **u:amir**: Profile with social media link
- **u:lena**: Minimal profile, no interests
- **u:moses**: Graduate student with languages

### Task 4: Insert Post Documents
Inserted 2 post documents:
- **p:001**: Post with tags and embedded comments array
- **p:002**: Post with location information

### Task 5: Import Reactions from CSV
```bash
mongoimport --db campusconnect --collection reactions \
  --type csv --headerline --file reactions.csv
```

### Task 6: Query Operations

#### Query a: Find users by nested field
```javascript
db.users.find(
  { 'profile.city': 'Brooklyn' },
  { name: 1, email: 1, _id: 0 }
)
```
**Concept**: Querying nested documents using dot notation

#### Query b: Add to array (no duplicates)
```javascript
db.users.updateOne(
  { _id: 'u:jada' },
  { $addToSet: { majors: 'AI' } }
)
```
**Concept**: `$addToSet` adds element only if it doesn't exist

#### Query c: Remove from array
```javascript
db.users.updateOne(
  { _id: 'u:jada' },
  { $pull: { interests: 'k-pop' } }
)
```
**Concept**: `$pull` removes matching array elements

#### Query d: Find posts by author
```javascript
db.posts.find({ authorId: 'u:amir' })
```

#### Query e: Add to nested array
```javascript
db.posts.updateOne(
  { _id: 'p:002' },
  {
    $push: {
      comments: {
        userId: 'u:jada',
        text: "Let's go",
        at: ISODate('2025-11-06T01:25:00Z')
      }
    }
  }
)
```
**Concept**: `$push` adds element to array (allows duplicates)

#### Query f: Add tag to array (no duplicates)
```javascript
db.posts.updateOne(
  { _id: 'p:001' },
  { $addToSet: { tags: 'announcement' } }
)
```

#### Query g: Find and sort
```javascript
db.reactions.find({ postId: 'p:001' }).sort({ at: 1 })
```
**Concept**: Sorting results in ascending order

#### Query h: Update field
```javascript
db.reactions.updateOne(
  { reactionId: 'r4' },
  { $set: { type: 'like' } }
)
```
**Concept**: `$set` updates field value

#### Query i: Projection (select fields)
```javascript
db.reactions.find(
  { userId: 'u:lena' },
  { reactionId: 1, type: 1, _id: 0 }
)
```
**Concept**: Projection selects only specified fields

## 🚀 Usage

### Setting Up MongoDB

1. **Start MongoDB**:
```bash
mongod
```

2. **Connect to MongoDB Shell**:
```bash
mongosh
```

3. **Run Commands**:
```bash
# Load and execute commands
mongosh < submission/mongodb_commands.js

# OR execute interactively
mongosh
use campusconnect
# ... paste commands from mongodb_commands.js
```

### Importing CSV Data

```bash
mongoimport --db campusconnect --collection reactions \
  --type csv --headerline --file reactions.csv
```

## 📊 Key MongoDB Concepts Demonstrated

### Document-Oriented Model
- **Flexible Schema**: Documents can have different structures
- **Nested Documents**: Embed related data (profile, location, comments)
- **Arrays**: Store lists (majors, interests, tags, comments)

### Query Operations
- **find()**: Query documents with filters
- **findOne()**: Get single document
- **Projection**: Select specific fields
- **Sort**: Order results

### Update Operations
- **$set**: Set field value
- **$addToSet**: Add to array (no duplicates)
- **$pull**: Remove from array
- **$push**: Add to array (allows duplicates)

### Data Import
- **mongoimport**: Import CSV/JSON data
- **Header line**: Use first row as field names

## 🎓 Learning Outcomes

- ✅ Designed MongoDB document schema
- ✅ Created collections and inserted documents
- ✅ Worked with nested documents and arrays
- ✅ Performed queries on nested fields
- ✅ Used array update operators effectively
- ✅ Imported data from CSV files
- ✅ Understood differences between SQL and NoSQL

## 🔄 SQL vs NoSQL Comparison

### SQL (Relational)
- Fixed schema (tables, columns)
- Normalized data (separate tables)
- JOINs for relationships
- ACID transactions

### NoSQL (MongoDB)
- Flexible schema (documents)
- Denormalized data (embedded documents)
- No JOINs (embed or reference)
- Eventual consistency

## 📚 When to Use MongoDB

**Good for:**
- Flexible, evolving schemas
- Document-oriented data (user profiles, posts)
- Rapid development and iteration
- Horizontal scaling
- Semi-structured data

**Not ideal for:**
- Complex transactions
- Strong consistency requirements
- Complex JOINs across many collections
- Fixed, well-defined schemas

## 📖 References

- MongoDB Documentation: https://docs.mongodb.com/
- MongoDB University: https://university.mongodb.com/
- MongoDB Shell (mongosh): https://www.mongodb.com/docs/mongodb-shell/

---

*This assignment demonstrates understanding of NoSQL document databases and their use cases, particularly for flexible, schema-less data like social media platforms.*

