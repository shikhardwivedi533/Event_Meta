<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Manage Events - Admin Dashboard</title>

<style>
* { box-sizing: border-box; }
body {
    margin: 0;
    font-family: "Segoe UI", Arial, sans-serif;
    background: #f1f5f9;
}

/* ===== TOP BAR ===== */
.topbar {
    height: 60px;
    background: #0f172a;
    color: white;
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 0 25px;
}
.logout-btn {
    background: #ef4444;
    color: white;
    padding: 7px 15px;
    text-decoration: none;
    border-radius: 6px;
    font-size: 14px;
}

/* ===== LAYOUT ===== */
.layout { display: flex; }

/* ===== SIDEBAR ===== */
.sidebar {
    width: 230px;
    min-height: calc(100vh - 60px);
    background: #1e293b;
    padding-top: 20px;
}
.sidebar h3 {
    color: #e5e7eb;
    text-align: center;
}
.sidebar a {
    display: block;
    color: #cbd5f5;
    padding: 12px 25px;
    text-decoration: none;
}
.sidebar a:hover { background: #334155; }

/* ===== CONTENT ===== */
.content { flex: 1; padding: 30px; }
.page-header {
    display: flex;
    justify-content: space-between;
    margin-bottom: 20px;
}
.add-event-btn {
    background: #3b82f6;
    color: white;
    padding: 10px 18px;
    border: none;
    border-radius: 6px;
    cursor: pointer;
}

/* ===== FORM ===== */
.form-container {
    background: white;
    padding: 20px;
    border-radius: 10px;
    display: none;
    margin-bottom: 30px;
}
.form-container.active { display: block; }
.form-row { display: flex; gap: 15px; margin-bottom: 15px; }
.form-group { flex: 1; }
.form-control {
    width: 100%;
    padding: 10px;
    border: 1px solid #ccc;
    border-radius: 6px;
}
.submit-btn {
    background: #10b981;
    color: white;
    padding: 10px 20px;
    border: none;
    border-radius: 6px;
}
.cancel-btn {
    background: #9ca3af;
    color: white;
    padding: 10px 20px;
    border: none;
    border-radius: 6px;
}

/* ===== TABLE ===== */
.events-table {
    background: white;
    border-radius: 10px;
    overflow: hidden;
}
table { width: 100%; border-collapse: collapse; }
th, td {
    padding: 14px;
    border-bottom: 1px solid #eee;
}
.event-image {
    width: 60px;
    height: 40px;
    object-fit: cover;
}
.action-btn {
    padding: 6px 10px;
    border-radius: 4px;
    border: none;
    cursor: pointer;
}
.edit-btn { background: #3b82f6; color: white; }
.delete-btn { background: #ef4444; color: white; }
</style>
</head>

<body>

<!-- TOP BAR -->
<div class="topbar">
    <h2>EventMeta Admin</h2>
    <a href="#" class="logout-btn">Logout</a>
</div>

<div class="layout">

<!-- SIDEBAR -->
<div class="sidebar">
    <h3>Admin Menu</h3>
    <a href="#">Dashboard</a>
    <a href="#" style="background:#334155">Manage Events</a>
    <a href="#">Users</a>
</div>

<!-- CONTENT -->
<div class="content">

<div class="page-header">
    <h2>Manage Events</h2>
    <button class="add-event-btn" onclick="showForm()">+ Add Event</button>
</div>

<!-- EVENT FORM -->
<div class="form-container" id="eventForm">
    <div class="form-row">
        <div class="form-group">
            <input type="text" id="name" class="form-control" placeholder="Event Name">
        </div>
        <div class="form-group">
            <input type="text" id="city" class="form-control" placeholder="City">
        </div>
    </div>

    <div class="form-row">
        <div class="form-group">
            <input type="date" id="date" class="form-control">
        </div>
        <div class="form-group">
            <input type="number" id="price" class="form-control" placeholder="Price">
        </div>
    </div>

    <button class="submit-btn" onclick="addEvent()">Save</button>
    <button class="cancel-btn" onclick="hideForm()">Cancel</button>
</div>

<!-- EVENTS TABLE -->
<div class="events-table">
<table>
<thead>
<tr>
<th>Name</th>
<th>City</th>
<th>Date</th>
<th>Price</th>
<th>Actions</th>
</tr>
</thead>
<tbody id="tableBody"></tbody>
</table>
</div>

</div>
</div>

<script>
let events = [];

function showForm() {
    document.getElementById("eventForm").classList.add("active");
}
function hideForm() {
    document.getElementById("eventForm").classList.remove("active");
}

function addEvent() {
    const e = {
        name: name.value,
        city: city.value,
        date: date.value,
        price: price.value
    };
    events.push(e);
    render();
    hideForm();
}

function render() {
    tableBody.innerHTML = "";
    events.forEach((e, i) => {
        tableBody.innerHTML += `
        <tr>
            <td>${e.name}</td>
            <td>${e.city}</td>
            <td>${e.date}</td>
            <td>?${e.price}</td>
            <td>
                <button class="action-btn delete-btn" onclick="del(${i})">Delete</button>
            </td>
        </tr>`;
    });
}

function del(i) {
    events.splice(i,1);
    render();
}
</script>

</body>
</html>
