# ScribePass

**Read. Summarise. Earn.**

ScribePass is a web-based writing and learning platform built with Ruby on Rails. It allows registered writers to access writing assignments, submit summaries, track their earnings, and request withdrawals. Administrators manage assignments, review submissions, verify registration payments, and process writer withdrawals.

**Live application:** https://scribe-pass-5.onrender.com

## Features

### Writer accounts
- User registration and login.
- Secure password authentication.
- Password reset functionality.
- Writer profiles and account settings.
- Registration payment submission and verification.

### Writing assignments
- Browse published writing assignments.
- Access trial and paid assignments.
- Read assignment instructions and articles.
- Submit written summaries.
- Track submission status.
- Timed assignments with submission autosaving and finalization.

### Earnings and withdrawals
- Track earnings from approved writing submissions.
- View pending, available and paid earnings.
- Configure M-Pesa, bank transfer or PayPal payout details.
- Request combined withdrawals.
- Track withdrawal request status and payment records.

### Administrator features
- Manage writing assignments.
- Review and approve or reject submissions.
- Review registration payment references.
- Verify or reject writer registration payments.
- Review, approve and reject withdrawal requests.
- Record completed withdrawal payments.

## Technology Stack

- **Backend:** Ruby on Rails
- **Language:** Ruby
- **Database:** SQLite for development and testing; PostgreSQL for production
- **Frontend:** HTML, CSS, JavaScript, Hotwire and Stimulus
- **Authentication:** Rails `has_secure_password`
- **Background jobs:** Active Job and Solid Queue
- **Email:** Action Mailer with SMTP
- **Deployment:** Docker and Render

## Payment Information

ScribePass supports registration payment verification and writer payout management.

Registration payment instructions are provided through the application. Writers submit transaction references for administrator verification.

Supported withdrawal methods:
- M-Pesa
- Bank transfer
- PayPal

## Security

Security measures implemented include:
- Password hashing using Rails authentication.
- Session reset after successful login.
- Time-limited password reset tokens.
- Server-side validation of user-submitted information.
- Administrator authorization checks.
- Protected writer payment and withdrawal workflows.
- Sensitive credentials kept outside the public source code.

## Getting Started

### Requirements
- Ruby 3.2.3
- Bundler
- SQLite3 for local development
- PostgreSQL for production deployment
- Node.js if required by your local asset tooling

### Installation

Clone the repository:

```bash
git clone https://github.com/Maureenmwongela/scribe_pass.git
cd scribe_pass
```

Install dependencies:

```bash
bundle install
```

Prepare the database:

```bash
bin/rails db:prepare
```

Start the development server:

```bash
bin/rails server
```

Open:

```text
http://localhost:3000
```

### Configuration

Configure application credentials and environment variables for production services before deployment.

Email delivery requires valid SMTP credentials. Production database configuration requires the appropriate database connection URL.

Never commit local environment files or Rails master keys.

## Testing

Run the automated test suite:

```bash
bin/rails test
```

## Project Purpose

ScribePass was developed to provide a structured platform for writing assignments, learning, submission review and writer earnings management.

The project demonstrates practical application development using Ruby on Rails, relational databases, authentication, authorization, background processing, payment workflows and deployment configuration.

## Author

**Maureen Mwongela**

GitHub: https://github.com/Maureenmwongela

## License

No open-source license has been specified yet. All rights remain with the copyright holder unless a license is added.
