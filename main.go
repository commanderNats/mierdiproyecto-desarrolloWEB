package main

import (
	"database/sql"
	"fmt"
	"log"
	"net/http"
	"strings"

	_ "github.com/go-sql-driver/mysql" 

	"github.com/FLIPBOOK_DESARROLLO_PROYECTO/desarrollo_backend/http_handler"
	"github.com/FLIPBOOK_DESARROLLO_PROYECTO/desarrollo_backend/repository"
)

func main() {
	// --- 1. Database Connection Setup ---
	// DSN updated to use the 'mysql' service name and credentials from docker-compose.yml
	dsn := "flipbook_user:apppass123@tcp(mysql:3306)/flipbook_database?parseTime=true"
	
	db, err := sql.Open("mysql", dsn)
	if err != nil {
		log.Fatalf("Error opening database connection: %v", err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Fatalf("Error connecting to database: %v", err)
	}
	fmt.Println("✅ Successfully connected to MySQL database!")

	// --- 2. Initialize Repositories ---
	userRepo := &repository.UserRepository{DB: db}
	movieRepo := &repository.MovieRepository{DB: db}

	// --- 3. Initialize Handlers ---
	userHandler := &http_handler.UserHandler{Repo: userRepo}
	movieHandler := &http_handler.MovieHandler{Repo: movieRepo}

	// --- 4. Setup Router ---
	http.HandleFunc("/api/v1/users/", userHandler.HandleUserRequests)
	http.HandleFunc("/api/v1/lists/", movieHandler.HandleMovieRequests)

	// --- 5. Start Server ---
	port := ":8080"
	fmt.Printf("🚀 Server starting on http://localhost%s...\n", port)
	log.Fatal(http.ListenAndServe(port, nil))
}

// HandleUserRequests (and HandleMovieRequests implementation remains the same...)
func (h *http_handler.UserHandler) HandleUserRequests(w http.ResponseWriter, r *http.Request) {
	path := r.URL.Path
	
	switch {
	case strings.HasSuffix(path, "/profile") && r.Method == "GET":
		h.GetUserProfile(w, r)
	default:
		http.Error(w, "Not Found", http.StatusNotFound)
	}
}

func (h *http_handler.MovieHandler) HandleMovieRequests(w http.ResponseWriter, r *http.Request) {
	path := r.URL.Path

	if strings.HasPrefix(path, "/api/v1/lists/") && r.Method == "GET" {
		parts := strings.Split(strings.Trim(path, "/"), "/")
		
		if len(parts) == 4 { 
			h.GetMovieListDetails(w, r)
			return
		}
	}
	
	http.Error(w, "Not Found", http.StatusNotFound)
}