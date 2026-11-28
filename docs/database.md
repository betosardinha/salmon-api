# Database

```mermaid
erDiagram
    CUSTOMER ||--O{ SESSION : has

    CUSTOMER {
      boolean active
      string email
      datetime email_verified_at
      datetime last_sign_in_at
      string name
      string password_digest
    }

    SESSION {
      string ip_address
      string token
      string user_agent
    }
```