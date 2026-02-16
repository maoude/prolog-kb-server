#  Prolog Knowledge Base Server

Dockerized SWI-Prolog HTTP interface for rule-based AI systems.

This project allows students to:

- Write Prolog facts and rules
- Execute queries through a web interface
- Run everything safely in a Docker container
- Experiment with logic-based AI

---

#  Requirements

You must have installed:

- Docker Desktop (Windows/Mac)  
  https://www.docker.com/products/docker-desktop

Verify installation:

```bash
docker version
 Quick Start (Students)
1 Clone the repository
bash
Copy code
git clone https://github.com/maoude/prolog-kb-server.git
cd prolog-kb-server
2 Start the server
bash
Copy code
docker compose up -d --build
3 Open in browser
arduino
Copy code
http://localhost:3050
You now have a local Prolog web interface running 

 Stop the server
bash
Copy code
docker compose down
 Example Knowledge Base
Paste into the KB editor:

prolog
Copy code
parent(ali, sara).
parent(sara, lina).

grandparent(X,Y) :- parent(X,Z), parent(Z,Y).
Query:

prolog
Copy code
grandparent(ali, Who).
 Architecture
SWI-Prolog

HTTP JSON API

Sandboxed execution

Docker containerized runtime

Each request:

Loads rules into an isolated module

Executes query safely

Returns JSON results

 Safety
Execution is sandboxed

Unsafe goals are rejected

2-second time limit per query

 Project Structure
pgsql
Copy code
prolog-kb-server/

 docker-compose.yml
 Dockerfile
 src/
    server.pl
    main.pl
    rules.pl
    facts.pl
    index.html
 Educational Goals
This project is designed to teach:

Logic programming

Rule-based reasoning

Knowledge representation

Safe server-side execution

Dockerized deployment

 Instructor
Dr. Mohamad Aoude
Faculty of Engineering
Lebanese University

Happy reasoning 
