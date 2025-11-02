# Project Overview

## What is Omegasite?

Omegasite is a modern, real-time blog and content management system built with **Phoenix Framework** and **LiveView**. It combines server-side rendering with real-time interactivity, providing a seamless user experience without requiring JavaScript frameworks.

## Key Features

### 1. User Authentication
- User registration and account creation
- Email confirmation workflow
- Password reset functionality
- Session management
- Secure password hashing with bcrypt

### 2. Blog Post Management
- Create, read, update, and delete blog posts
- Rich text content support
- Featured images for posts
- Slug-based URLs for SEO
- Draft and published states
- Timestamps for creation and updates

### 3. Content Organization
- Categorize posts into multiple categories
- Many-to-many relationship between posts and categories
- Easy browsing by category
- Hierarchical content structure

### 4. Real-time Comments
- Live comment system on posts
- Comments tied to users and posts
- Real-time comment creation without page refresh
- Comment deletion by authors
- Chronological comment ordering

### 5. Real-time Updates
- LiveView handles all interactivity
- Phoenix PubSub for real-time messaging
- Live component updates
- Responsive UI feedback

## Technology Stack

### Backend
- **Elixir 1.17.3** - Functional programming language
- **Phoenix 1.6.16** - Web framework
- **Phoenix LiveView 0.17.14** - Real-time web framework
- **Ecto 3.13.4** - Database abstraction layer
- **PostgreSQL 16** - Relational database

### Frontend
- **Tailwind CSS** - Utility-first CSS framework
- **Esbuild** - JavaScript bundler
- **Phoenix HTML** - HTML rendering

### DevOps
- **Docker** - Container platform
- **Docker Compose** - Container orchestration

## Architecture Highlights

### MVC-style Organization
```
lib/omegasite/
├── accounts/          # User management
│   ├── user.ex
│   ├── user_token.ex
│   └── user_notifier.ex
├── blog/              # Blog content
│   ├── post.ex
│   ├── category.ex
│   ├── comment.ex
│   └── post_category.ex
├── accounts.ex        # Accounts context
├── blog.ex            # Blog context
├── repo.ex            # Database repository
└── application.ex     # App supervision tree
```

### LiveView Components
```
lib/omegasite_web/live/
└── blog_live/
    ├── index.ex           # Posts listing
    ├── index.html.heex    # Posts table
    ├── form_component.ex  # Post editor
    ├── show.ex            # Post detail view
    ├── show.html.heex     # Post display
    └── comment_component.ex # Comment form
```

## Data Flow

### Creating a Blog Post
1. User navigates to `/blog/posts/new`
2. FormComponent renders create form
3. User submits form with post data
4. Blog context validates and creates post
5. Post is inserted into database
6. LiveView updates posts list in real-time
7. User is redirected to posts list

### Commenting on a Post
1. Authenticated user views post detail page
2. CommentComponent displays comment form
3. User submits comment
4. Comment is created with user_id and post_id
5. Comment appears in real-time on the page
6. All viewers see new comment immediately

## Key Design Decisions

### Why LiveView?
- No separate JavaScript framework needed
- Server-side state management
- Real-time updates built-in
- Simpler deployment and maintenance
- Great for content-heavy sites

### Database Relationships
- Posts have one Author (User)
- Posts have many Comments
- Posts have many Categories (many-to-many)
- Comments have one Author and one Post

### Context Pattern
- `Omegasite.Blog` handles all blog operations
- `Omegasite.Accounts` handles user operations
- Clear separation of concerns
- Easy to test and maintain

## Security Features

- **Authentication**: User login and registration
- **Authorization**: Only authenticated users can create posts
- **Password Security**: bcrypt hashing with configurable rounds
- **CSRF Protection**: Cross-site request forgery prevention
- **SQL Injection Prevention**: Parameterized queries with Ecto
- **XSS Prevention**: HEEx template escaping

## Performance Characteristics

- **Database**: PostgreSQL for reliability and ACID compliance
- **Caching**: Built-in through Ecto query optimization
- **Real-time**: WebSocket connections for live updates
- **Scalability**: Horizontal scaling possible with proper deployment

## Deployment Options

- **Docker**: Containerized deployment
- **Fly.io**: Elixir-friendly cloud platform
- **Traditional VPS**: Any server with Erlang runtime
- **Kubernetes**: For large-scale deployments

## Future Enhancement Possibilities

- File uploads for featured images and attachments
- Search functionality across posts
- Advanced filtering and sorting
- User roles and admin panel
- Email notifications for comments
- RSS/Atom feed generation
- Full-text search with Elasticsearch
- Analytics and metrics tracking
- API endpoints for external integrations
