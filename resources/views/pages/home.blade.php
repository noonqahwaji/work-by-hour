<!DOCTYPE html>
<html>
<head>
    <title>My Website - Home</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        nav {
            background: #333;
            padding: 10px;
            margin-bottom: 20px;
        }
        nav a {
            color: white;
            text-decoration: none;
            margin-right: 15px;
            padding: 5px 10px;
        }
        nav a:hover {
            background: #555;
        }
        .container {
            background: white;
            padding: 20px;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        h1 {
            color: #333;
        }
    </style>
</head>
<body>
    <nav>
        <a href="/">Home</a>
        <a href="/about">About</a>
        <a href="/contact">Contact</a>
        <a href="/test">Test</a>
    </nav>
    
    <div class="container">
        <h1>Welcome to My Laravel Website!</h1>
        <p>This is my first Laravel view using Blade templates.</p>
        <p>Current time: {{ date('Y-m-d H:i:s') }}</p>
        
        <h2>Try these links:</h2>
        <ul>
            <li><a href="/test">Test Route</a></li>
            <li><a href="/hello">Hello Route</a></li>
            <li><a href="/greet/YourName">Greet Route</a></li>
        </ul>
    </div>
</body>
</html>