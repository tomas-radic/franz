# Franz

Franz is a Ruby on Rails application designed to interact with Apache Kafka. It provides a simple control panel to produce messages to various Kafka topics and consumes them using the Karafka framework.

## Features

- **Kafka Integration**: Easily produce and consume messages from Kafka topics.
- **Karafka Framework**: High-performance Ruby framework for Kafka-based applications.
- **Tailwind CSS**: Modern, utility-first CSS framework for a clean UI.
- **Dockerized Infrastructure**: One-command setup for Redis, Kafka, and Zookeeper.
- **Kafka UI**: Web-based interface to monitor your Kafka clusters.

## Prerequisites

Before running the application, ensure you have the following installed:

- **Ruby**: 3.2+ (as specified in `.ruby-version` or `Gemfile`)
- **Docker & Docker Compose**: For running the infrastructure (Kafka, Redis, etc.)

## Getting Started

Follow these steps to get the application up and running:

### 1. Install Dependencies

Run the following command to install the required Ruby gems:

```bash
bundle install
```

### 2. Start the Infrastructure

Start Kafka, Zookeeper, Redis, and Kafka UI using Docker Compose:

```bash
docker-compose up -d
```

You can verify that Kafka is running by visiting the Kafka UI at [http://localhost:8080](http://localhost:8080).

### 3. Configuration

**Kafka topics**:
You can find kafka topics configuration in `config/application.rb` under `config.kafka_topics` key.

`config.kafka_topics = %w[topic1 topic2 topic3]`


### 4. Run the Application

To start the Rails server and the Tailwind CSS watcher simultaneously, use the provided development script:

```bash
bin/dev
```

This will start:
- **Rails Server** at [http://localhost:3000](http://localhost:3000)
- **Tailwind CSS Watcher** to automatically compile styles.

### 5. Run the Karafka Consumer

In a separate terminal window, start the Karafka consumer to process messages:

```bash
bundle exec karafka server
```

## Usage

1.  Open your browser and navigate to [http://localhost:3000](http://localhost:3000).
2.  Use the **Control Panel** to select a topic, enter a payload, and specify the number of messages to produce.
3.  Click **Produce**.
4.  Check the terminal where `karafka server` is running to see the consumed messages logged in real-time.

## Project Structure

- `app/consumers/`: Contains Karafka consumer logic.
- `app/services/`: Contains Kafka producer services.
- `config/application.rb`: Configures the available Kafka topics.
- `karafka.rb`: Main configuration and routing for the Karafka framework.
- `docker-compose.yml`: Defines the infrastructure services.
