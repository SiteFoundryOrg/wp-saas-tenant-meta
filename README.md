# WordPress SaaS Platform - Taiwan Market

> A WordPress hosting SaaS platform specifically designed for the Taiwan market, offering differentiated features and localized services.

## Project Overview

This project aims to build a WordPress hosting platform similar to Bluehost/Hostinger, but specifically tailored for Taiwan customers with unique features and competitive pricing.

**Current Stage:** MVP Development

---

## Table of Contents

- [Feature List](#feature-list)
  - [MVP Core Features](#mvp-core-features-phase-1)
  - [Mid-term Features](#mid-term-features-phase-2)
  - [Long-term Features](#long-term-features-phase-3)
- [Pricing Tiers](#pricing-tiers)
- [Development Roadmap](#development-roadmap)
- [Market Differentiation](#market-differentiation)

---

## Feature List

### MVP Core Features (Phase 1)

These are the minimum viable features that allow users to launch and experience their website immediately:

#### 1. Website Deployment
- One-click WordPress/simple website template deployment
- Automatic SSL configuration (Let's Encrypt)
- Basic domain management (subdomain or custom domain via CNAME)

#### 2. Storage & Resource Management
- SSD storage (starting from 10-20GB)
- Basic bandwidth limits (fair usage policy)
- Single site support (MVP limitation)

#### 3. Backup & Recovery
- Weekly automatic backups with 7-day retention
- Simple restore UI

#### 4. User Management & Account System
- User registration and login
- Basic user profile management

#### 5. Control Panel
- Website status overview (storage usage, bandwidth, backup status)
- FTP/Database credentials display (simplified hPanel-like interface)

#### 6. Technical Support
- Online ticket/email support system
- FAQ and tutorial documentation

---

### Mid-term Features (Phase 2)

To be developed 2-3 months after MVP launch:

#### 1. Multi-site Support
- Support for 3-5 websites per account
- Subdomain and multi-database management

#### 2. Performance & Resource Upgrades
- Enhanced CPU/RAM for higher-tier plans
- Storage upgrade packages

#### 3. Advanced Backup
- Daily backups with 30-day retention
- Optional incremental or project-specific backups

#### 4. Domain Privacy & Security
- Free or paid domain privacy protection
- Automatic SSL renewal and basic DDoS protection

#### 5. Email Support
- Free mailbox with storage limits
- Higher-tier plans with more mailboxes and storage

#### 6. Basic E-commerce Support
- One-click WooCommerce installation
- Payment and logistics integration guides

---

### Long-term Features (Phase 3)

Advanced features for product maturity, differentiation, and upselling:

#### 1. E-commerce Specialized Plans
- High-frequency backups with daily restore points
- Advanced security (malware protection, automatic firewall)
- Dedicated IP and high-performance resources

#### 2. Developer & Team Plans
- SSH, Git, and Cron job support
- API/CLI for website management
- CI/CD support (automatic WordPress theme/plugin deployment)

#### 3. Value-added Feature Packages
- Advanced SEO and speed optimization
- Premium email packages
- Automated website monitoring and traffic reports

#### 4. Regional Optimization
- Taiwan-specific CDN and localized resources
- Chinese language tutorials and customer support

## Pricing Tiers

Differentiated pricing designed specifically for the Taiwan market:

| Tier | Core Features | Additional Resources | Target Audience |
|------|---------------|---------------------|-----------------|
| **Starter** | Single site<br>10-20GB SSD storage<br>Weekly backups<br>Basic SSL<br>Single mailbox | Basic bandwidth limits<br>Simple control panel | Personal blogs<br>Small brands<br>Startups |
| **Growth** | 3-5 sites<br>50GB SSD storage<br>Weekly backups + restore<br>Domain management | Medium performance (CPU/RAM)<br>Multiple mailboxes<br>Basic support | Small businesses<br>Multi-site operators<br>Content creators |
| **Pro** | Unlimited sites<br>100GB SSD storage<br>Daily backups + 30-day restore<br>Domain privacy<br>Advanced control panel | High-performance resources<br>Advanced email<br>Multi-site security suite | Medium enterprises<br>High-traffic websites<br>Small e-commerce |
| **E-Commerce** | Pro features +<br>WooCommerce integration<br>Payment/logistics setup | Dedicated IP<br>High-frequency backups<br>Security protection<br>E-commerce tutorials | Online stores<br>Shopping websites<br>SaaS resellers |
| **Developer**<br>(Add-on/Optional) | SSH/Git access<br>API/CLI management<br>Automated deployment<br>Advanced Cron jobs | CI/CD support<br>Developer tools<br>Flexible resources | Development teams<br>SaaS builders<br>Hosting resellers |

> **MVP Strategy:** Launch with **Starter** and **Growth** tiers only. Design higher-tier features but keep them locked for future upselling opportunities.

## Development Roadmap

### MVP Implementation Priority (Phase 1)

1. **Website Deployment Foundation**
   - WordPress template/Docker container deployment
   - Automatic SSL setup

2. **User Management System**
   - Registration, login, and basic profile management

3. **Control Panel UI**
   - Storage usage and website status display

4. **Basic Backup Functionality**
   - Weekly automatic backups with simple restore

5. **Bandwidth & Resource Monitoring**
   - Basic bandwidth metering and alerts

6. **Support System**
   - Ticket system or online form
   - FAQ documentation

### Post-MVP Iterations

After MVP launch, gradually add:

- **Phase 2 (2-3 months):**
  - Multi-site support
  - Resource upgrades
  - Daily backups
  - Email system

- **Phase 3 (6+ months):**
  - E-commerce support features
  - Developer/team plan features
  - Advanced security
  - Taiwan-specific CDN and localization

---

## Market Differentiation

### Key Advantages for Taiwan Market

1. **Localized Infrastructure**
   - Taiwan-based servers for optimal performance
   - Local CDN integration

2. **Language & Support**
   - Full Traditional Chinese interface
   - Chinese-language documentation and tutorials
   - Taiwan-based customer support team

3. **Payment Integration**
   - Support for Taiwan payment gateways (綠界、藍新等)
   - Taiwan invoice system integration

4. **E-commerce Focus**
   - One-click integration with Taiwan logistics providers
   - Pre-configured WooCommerce for Taiwan market

5. **Compliance**
   - Taiwan data privacy regulations compliance
   - Local business requirements support

---

## Technical Stack (To Be Determined)

- **Infrastructure:** Docker/Kubernetes
- **Database:** MySQL/PostgreSQL
- **Control Panel:** Custom React/Vue.js application
- **Backup:** Automated backup scripts with S3-compatible storage
- **Monitoring:** Prometheus/Grafana stack

---

## Next Steps

1. Finalize technical architecture
2. Set up development environment
3. Begin MVP Phase 1 development
4. Plan beta testing with select Taiwan customers
5. Iterate based on feedback

---

**Last Updated:** November 2025  
**Project Status:** Planning & MVP Development
