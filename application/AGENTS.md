# Application build commands

Run these commands from `application/`.

- **Full build with tests**: `./mvnw clean verify`
- **Single test class**: `./mvnw test -Dtest=com.example.MyTestClass`
- **Run application**: `./mvnw spring-boot:run`
- **Code formatting**: `./mvnw spotless:apply`
- **Docker image build**: `./mvnw clean compile spring-boot:build-image -DskipTests`
