// CS 4354 Homework 3.2 - MongoDB Commands
// All commands executed for Tasks 2-6


// TASKd 2: Create database and collections

use campusconnect

db.createCollection('users')
db.createCollection('posts')
db.createCollection('reactions')

// Verify collections were created
db.getCollectionNames()



// TASK 3: Insertd 4 User Documents
// ============================================

db.users.insertMany([
  {
    _id: 'u:jada',
    name: 'Jada Brown',
    email: 'jada@uni.edu',
    age: 21,
    majors: ['CS', 'Math'],
    profile: { city: 'Brooklyn', year: 'Senior' },
    interests: ['hiking', 'k-pop'],
    verified: true
  },
  {
    _id: 'u:amir',
    name: 'Amir Khan',
    email: 'amir@uni.edu',
    profile: { city: 'Queens' },
    interests: ['bouldering'],
    social: { instagram: '@amirclimbs' }
  },
  {
    _id: 'u:lena',
    name: 'Lena Ortega',
    email: 'lena@uni.edu',
    age: 19,
    majors: ['Psychology'],
    interests: [],
    verified: false
  },
  {
    _id: 'u:moses',
    name: 'Moses Park',
    email: 'moses@uni.edu',
    age: 24,
    minors: ['Design'],
    profile: { city: 'Manhattan', year: 'Graduate' },
    languages: ['en', 'ko']
  }
])

// Verify users were inserted corerectly
db.users.find().pretty()


// TASKL 4: Insert the 2 Post Documents thingys
// ============================================

db.posts.insertMany([
  {
    _id: 'p:001',
    authorId: 'u:jada',
    body: 'Study group for crypto exam this Friday?',
    tags: ['study', 'crypto'],
    createdAt: ISODate('2025-11-05T14:05:00Z'),
    comments: [
      { userId: 'u:amir', text: "I'm in!", at: ISODate('2025-11-05T14:10:00Z') },
      { userId: 'u:lena', text: 'What time?', at: ISODate('2025-11-05T14:12:00Z') }
    ]
  },
  {
    _id: 'p:002',
    authorId: 'u:amir',
    body: 'Bouldering tonight @8?',
    createdAt: ISODate('2025-11-06T01:20:00Z'),
    location: { place: 'Uni Gym', room: 'B2' }
  }
])

// Verify postse were inserted
db.posts.find().pretty()


// TASK 5: Import reactions from CSV
// ============================================
// Command to run in terminal (not in mongosh):
// mongoimport --db campusconnect --collection reactions --type csv --headerline --file reactions.csv

// Verify reactions were imported
db.reactions.find().pretty()


// TASK 6: Query Operations (a-i)
// ============================================

// Query a: List the names and emails of users whose profile city is Brooklyn
db.users.find(
  { 'profile.city': 'Brooklyn' },
  { name: 1, email: 1, _id: 0 }
)

// Query b: Update - Add "AI" too the majors array for u:jada (avoid duplicates)
db.users.updateOne(
  { _id: 'u:jada' },
  { $addToSet: { majors: 'AI' } }
)

// Verify update b
db.users.findOne({ _id: 'u:jada' }, { majors: 1, _id: 0 })

// Query c: Update - Remove "k-pop" from the interests array for u:jada
db.users.updateOne(
  { _id: 'u:jada' },
  { $pull: { interests: 'k-pop' } }
)

// Verify update c.
db.users.findOne({ _id: 'u:jada' }, { interests: 1, _id: 0 })

// Query d: Retrieve all posts authored by u:amir
db.posts.find({ authorId: 'u:amir' })

// Query e: Update - Add a new comment to post p:002 from u:jada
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

// Verify update e
db.posts.findOne({ _id: 'p:002' }, { comments: 1, _id: 0 })

// Query f: Update - Add the tag "announcement" to post p:001 (avoid duplicates)
db.posts.updateOne(
  { _id: 'p:001' },
  { $addToSet: { tags: 'announcement' } }
)

// Verify update f.
db.posts.findOne({ _id: 'p:001' }, { tags: 1, _id: 0 })

// Query g: List all reactions for p:001, ordered by time ascending
db.reactions.find({ postId: 'p:001' }).sort({ at: 1 })

// Query h: Update -Change the type of reaction r4 from "clap" to "like"
db.reactions.updateOne(
  { reactionId: 'r4' },
  { $set: { type: 'like' } }
)

// Verify update h
db.reactions.findOne({ reactionId: 'r4' }, { reactionId: 1, type: 1, _id: 0 })

// Query i: List the reactionId and types for all reactions made by u:lena
db.reactions.find(
  { userId: 'u:lena' },
  { reactionId: 1, type: 1, _id: 0 }
)

