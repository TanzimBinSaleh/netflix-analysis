# Netflix Data Analysis: Comprehensive Streaming Content Analytics

![Netflix Logo](dashboard/Netflix.png)

## Introduction

Netflix is the world's leading streaming entertainment service with over 238 million paid memberships in more than 190 countries, enjoying TV series, documentaries and feature films across a wide variety of genres and languages. As of 2024, Netflix continues to dominate the streaming landscape with its vast content library and original productions.

This project presents a comprehensive analysis of Netflix's content catalog using advanced data engineering and analytics techniques. Through PostgreSQL-based ETL pipelines, I processed, cleaned, and normalized Netflix streaming data to uncover valuable insights about content trends, audience preferences, and global distribution patterns. The analysis is enhanced with interactive Tableau visualizations that provide clear, actionable insights for stakeholders.

![Netflix Analysis Overview](screenshots/netflix-schema.png)

## Objective

The primary goal of this project is to conduct an in-depth exploratory data analysis of Netflix's content catalog and deliver insights through professional data visualizations. This analysis addresses key business questions about Netflix's content strategy and market positioning:

1. **Content Portfolio Analysis**: What is the composition of Netflix's content library (movies vs. TV shows)?
2. **Temporal Trends**: How has content distribution evolved over time and across decades?
3. **Genre Intelligence**: What are the most popular genres for movies and TV shows respectively?
4. **Geographic Distribution**: Which countries are the primary content producers for Netflix?
5. **Quality Metrics**: What are the quality distributions based on IMDB ratings and user engagement?
6. **Content Characteristics**: How are runtime, seasons, and age certifications distributed?
7. **Top Performers**: Who are the leading actors and directors in Netflix's catalog?
8. **Audience Targeting**: What content duration and rating categories perform best?

## Tools and Technologies

**Data Engineering & Analytics:**

- **PostgreSQL** - Primary database engine for ETL processing and advanced analytics
- **SQL** - Complex queries, window functions, CTEs, and statistical analysis

**Data Visualization:**

- **Tableau** - Interactive dashboard development and business intelligence
- **Tableau Public** - Dashboard publishing and sharing

**Development Environment:**

- **macOS** - Development platform
- **Git** - Version control and project management

## Methodology

This project follows industry-standard data science practices:

1. **Extract, Transform, Load (ETL)** - Systematic data pipeline development
2. **Data Quality Assurance** - Comprehensive cleaning and validation processes
3. **Database Normalization** - Third Normal Form (3NF) schema design
4. **Exploratory Data Analysis** - Statistical analysis and pattern discovery
5. **Business Intelligence** - Professional visualization and dashboard development
6. **Documentation** - Complete project documentation and reproducible workflows

## Project Deliverables

✅ **Complete ETL Pipeline** - From raw CSV to analysis-ready database  
✅ **Normalized Database Schema** - PostgreSQL database in Third Normal Form  
✅ **Comprehensive Data Analysis** - 19 analytical queries covering all business questions  
✅ **Interactive Tableau Dashboard** - Professional BI dashboard with 15+ visualizations  
✅ **Screenshot Gallery** - Complete visualization portfolio  
✅ **Full Documentation** - Detailed technical documentation and methodology

## Dataset Overview

The analysis utilizes Netflix's comprehensive content dataset containing:

### Primary Data Sources

- **raw_titles.csv** - 5,808 Netflix titles with metadata
- **raw_credits.csv** - 77,214 cast and crew records
- **iso.csv** - Country code mappings for geographic analysis

### Final Processed Dataset

- **4,939 validated titles** after comprehensive data cleaning
- **Movies**: 3,309 (67.0% of catalog)
- **TV Shows**: 1,630 (33.0% of catalog)
- **Time Range**: Content spanning from 1953 to 2022

## Data Dictionary

### Core Content Table (show)

| Column           | Data Type   | Description                      |
| ---------------- | ----------- | -------------------------------- |
| show_id          | VARCHAR(15) | Unique identifier for each title |
| title            | TEXT        | Name of the movie or TV show     |
| runtime          | INTEGER     | Duration in minutes              |
| seasons          | INTEGER     | Number of seasons (0 for movies) |
| release_year     | INTEGER     | Year of release                  |
| imdb_score       | FLOAT       | IMDB rating (1.5 - 9.5 scale)    |
| imdb_votes       | FLOAT       | Number of IMDB user votes        |
| type_id          | INTEGER     | Foreign key to content type      |
| certification_id | INTEGER     | Foreign key to age certification |

### Supporting Tables

- **type** - Content categories (Movie, Show)
- **genre** - Content genres (Drama, Comedy, Action, etc.)
- **country** - Production countries with ISO codes
- **age_certification** - Rating classifications (G, PG, R, TV-MA, etc.)
- **actor/director** - Cast and crew information
- **Junction Tables** - Many-to-many relationships (show_genre, show_country, show_actor, show_director)

## ETL Pipeline Architecture

### Stage 1: Data Extraction (`Data Loading.sql`)

```sql
-- Create raw data tables
CREATE TABLE raw_titles(...);
CREATE TABLE raw_credits(...);

-- Load CSV data using PostgreSQL COPY
\copy raw_titles FROM 'raw_titles.csv' WITH DELIMITER ',' CSV HEADER;
\copy raw_credits FROM 'raw_credits.csv' WITH DELIMITER ',' CSV HEADER;
```

### Stage 2: Data Transformation (`Data Cleaning.sql`)

**Data Quality Issues Addressed:**

- ❌ **Null Value Handling**: Removed 557 records with missing critical data
- ✅ **Text Standardization**: Applied title case formatting and trimmed whitespace
- ✅ **Data Validation**: Eliminated zero runtime entries and invalid scores
- ✅ **Array Processing**: Cleaned genre and country list formatting
- ✅ **Default Value Assignment**: Set appropriate defaults for missing optional fields

### Stage 3: Database Normalization (`Data Normalization.sql`)

**Implemented Third Normal Form (3NF) Database Design:**

- **1NF**: Unnested array-like columns (genres, countries) into atomic values
- **2NF**: Created separate lookup tables with proper primary keys
- **3NF**: Eliminated transitive dependencies and redundant data storage

**Benefits Achieved:**

- 📊 **Data Integrity**: Foreign key constraints ensure consistency
- 🚀 **Query Performance**: Optimized joins and indexed lookups
- 💾 **Storage Efficiency**: Eliminated data redundancy
- 🔧 **Maintainability**: Clean, organized schema structure

### Stage 4: Advanced Analytics (`Data Analysis.sql`)

Implemented 19 comprehensive analytical queries covering:

- Content distribution and trends
- Statistical analysis (mean, variance, standard deviation)
- Geographic and temporal patterns
- Quality metrics and performance indicators

## Key Analytical Insights

### 📊 **Content Portfolio Composition**

- **Total Titles**: 4,939 (after data cleaning)
- **Movies**: 3,309 (67.0% of catalog)
- **TV Shows**: 1,630 (33.0% of catalog)
- **Netflix maintains a movie-heavy catalog with 2:1 movie-to-show ratio**

### 🎭 **Genre Distribution**

**Top Movie Genres:**

1. Drama - Leading category across all content
2. Comedy - Strong performance in both movies and shows
3. Action - Popular for movie content
4. International Movies - Growing segment
5. Thriller - Consistent audience engagement

**Top TV Show Genres:**

1. International TV Shows - Fastest growing category
2. Drama Series - Core content pillar
3. Comedy Series - Strong retention driver
4. Crime TV Shows - High engagement rates
5. Kids' TV - Family-friendly content

### 🌍 **Global Content Distribution**

**Top Content Producing Countries:**

1. **United States** - Dominant market leader
2. **India** - Major content contributor
3. **United Kingdom** - Strong European presence
4. **Canada** - Consistent North American producer
5. **France** - Leading European content creator

### ⭐ **Quality Metrics Analysis**

- **Average IMDB Score**: 6.53/10 (indicating good overall quality)
- **Score Range**: 1.5 - 9.5 (full spectrum representation)
- **Standard Deviation**: 1.15 (healthy score distribution)
- **Above-Average Content**: 2,469 titles (50% exceed platform average)

### 📅 **Temporal Content Trends**

- **Peak Release Years**: 2017-2019 (streaming wars era)
- **Decade Analysis**: 2011-2020 shows explosive growth
- **Content Acceleration**: 10x increase in annual releases since 2010
- **Future Trajectory**: Continued growth with quality focus

### 🎬 **Content Duration Analysis**

- **Average Runtime**: 81.6 minutes
- **Short Content** (≤60 min): 33% of catalog
- **Medium Content** (61-120 min): 45% of catalog
- **Long Content** (>120 min): 22% of catalog

### 🔞 **Age Certification Distribution**

1. **TV-MA** (14%) - Mature audiences priority
2. **R** (11%) - Adult content focus
3. **PG-13** (8%) - Teen-friendly content
4. **TV-14** (7%) - Broad family appeal
5. **Others** - Diverse rating categories

## Database Schema Design

### Conceptual Model

```
NETFLIX CONTENT ECOSYSTEM
├── Content (Movies/Shows)
├── People (Actors/Directors)
├── Classifications (Genres/Countries/Ratings)
└── Relationships (Many-to-Many associations)
```

### Physical Schema

![Database Schema](screenshots/netflix-schema.png)

**Core Tables:**

- `show` (Primary content table)
- `actor`, `director` (People entities)
- `genre`, `country`, `type`, `age_certification` (Classification tables)

**Junction Tables:**

- `show_genre`, `show_country`, `show_actor`, `show_director`

## Tableau Dashboard

### Interactive Analytics Dashboard

The comprehensive Tableau dashboard provides stakeholders with:

**📈 Executive Summary Views:**

- Content portfolio overview and KPIs
- Market share and competitive positioning
- Growth trends and performance metrics

**🎯 Content Strategy Insights:**

- Genre performance analysis
- Geographic market opportunities
- Quality benchmarking and ratings analysis

**👥 Audience Intelligence:**

- Demographic targeting insights
- Content preference patterns
- Engagement quality indicators

**📊 Operational Analytics:**

- Content pipeline analysis
- Production country performance
- Seasonal and temporal trends

### Visualization Gallery

The project includes 15 professional visualizations covering all aspects of Netflix content analysis:

#### **📊 Content Portfolio & Distribution**

- ![Movies vs Shows Distribution](screenshots/distribution-of-movies-and-shows-in-netflix.png)  
  _Analysis showing Netflix's content composition with 67% movies and 33% TV shows_

- ![Content Release Trends](screenshots/distribution-of-content-over-the-years.png)  
  _Temporal analysis revealing Netflix's explosive growth from 2010-2020 with peak content releases_

- ![Decade Content Distribution](screenshots/content-released-over-decades.png)  
  _Historical perspective showing content distribution across decades from 1950s to 2020s_

#### **🎭 Genre & Content Analysis**

- ![Genre Distribution Overview](screenshots/genre-distribution-in-netflix.png)  
  _Comprehensive genre breakdown highlighting Drama, Comedy, and Action as leading categories_

- ![Movies and Shows by Genre](screenshots/movies-and-shows-by-genre.png)  
  _Comparative analysis of genre preferences between movies and TV shows_

#### **🌍 Geographic Content Analysis**

- ![Global Content Distribution](screenshots/content-distribution-in-top-10-countries.png)  
  _Top 10 countries analysis showing US dominance with emerging markets like India and UK_

- ![Movies by Country](screenshots/movies-released-per-country.png)  
  _World map visualization displaying movie production distribution across countries_

- ![TV Shows by Country](screenshots/shows-released-per-country.png)  
  _Geographic heat map showing TV show production centers globally_

#### **⭐ Quality & Rating Analysis**

- ![IMDB Rating Distribution](screenshots/audience-rating-on-content.png)  
  _Quality analysis showing Netflix's content rating distribution and audience reception_

- ![Age Certification Distribution](screenshots/certification-distribution-in-netflix.png)  
  _Content rating breakdown revealing target audience preferences (TV-MA, R, PG-13)_

#### **🏆 Top Performers & Talent**

- ![Top 10 Movies](screenshots/top-10-movies-in-netflix.png)  
  _Highest-rated movies on Netflix based on IMDB scores and user engagement_

- ![Top 10 TV Series](screenshots/top-10-tv-series-in-netflix.png)  
  _Best-performing TV shows highlighting quality content across different genres_

- ![Top Netflix Actors](screenshots/top-actors-in-netflix.png)  
  _Most featured actors analysis showing content creation partnerships and star power_

- ![Top Netflix Directors](screenshots/top-directors-in-netflix.png)  
  _Leading directors by content volume revealing Netflix's creative collaboration patterns_

#### **🗄️ Technical Architecture**

- ![Database Schema](screenshots/netflix-schema.png)  
  _Entity Relationship Diagram showing normalized database design and table relationships_

## Technical Implementation

### Advanced SQL Features Utilized

- **Window Functions**: Percentage calculations and ranking
- **Common Table Expressions (CTEs)**: Complex analytical queries
- **Statistical Functions**: AVG, STDDEV, VARIANCE for data science
- **Array Processing**: Multi-value field normalization
- **Regular Expressions**: Text pattern matching and cleanup
- **Indexing Strategy**: Performance optimization for large datasets

## Business Recommendations

### 📊 **For Content Strategy Teams:**

- **Genre Focus**: Invest heavily in Drama and International content
- **Geographic Expansion**: Explore emerging markets (Japan, South Korea)
- **Quality Threshold**: Maintain IMDB scores above 6.5 for competitive advantage
- **Duration Optimization**: Focus on 90-120 minute movies for optimal engagement

### 💰 **For Business Development:**

- **Market Opportunities**: India and UK show strong growth potential
- **Content Partnerships**: Leverage international co-productions
- **Acquisition Strategy**: Target above-average rated content (>6.53 IMDB)
- **Portfolio Balance**: Maintain 65-70% movie, 30-35% show distribution

### 📈 **For Product Teams:**

- **Recommendation Engine**: Leverage genre and country preferences
- **User Experience**: Optimize for popular certification categories
- **Content Discovery**: Highlight quality metrics (IMDB scores, votes)
- **Personalization**: Geographic and cultural content matching

## Project Limitations & Future Enhancements

### Current Limitations

⚠️ **Data Currency**: Dataset current through May 2022  
⚠️ **Content Coverage**: Rigorous cleaning reduced dataset size

### Future Enhancement Opportunities

🚀 **Competitive Intelligence**: Multi-platform comparison analysis  
🚀 **Predictive Modeling**: Success prediction for new content

## Getting Started

### Prerequisites

- PostgreSQL 12+ installed
- Tableau Desktop or Tableau Public account
- Basic SQL and data analysis knowledge

### Setup Instructions

1. **Clone Repository**: Download project files
2. **Database Setup**: Create PostgreSQL database named 'netflix'
3. **Execute ETL Pipeline**:
   ```bash
   psql -d netflix -f sql/Data\ Loading.sql
   psql -d netflix -f sql/Data\ Cleaning.sql
   psql -d netflix -f sql/Data\ Normalization.sql
   psql -d netflix -f sql/Data\ Analysis.sql
   ```
4. **Tableau Integration**: Open `dashboard/netflix.twb` in Tableau
5. **Data Connection**: Connect Tableau to PostgreSQL database
