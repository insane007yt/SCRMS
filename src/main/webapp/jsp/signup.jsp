<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Sign up - SCRMS</title>
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css" rel="stylesheet">
  <style>
    body { background: #f6f7fb; }
    .card { border-radius: 1rem; }
  </style>
</head>
<body>
<div class="container py-5">
  <div class="row justify-content-center">
    <div class="col-md-6 col-lg-5">
      <div class="card shadow-sm">
        <div class="card-body p-4">
          <div class="d-flex align-items-center mb-3">
            <i class="bi bi-mortarboard-fill text-primary me-2" style="font-size: 1.5rem;"></i>
            <h4 class="mb-0">Create your account</h4>
          </div>

          <form id="signupForm" method="post" action="${pageContext.request.contextPath}/signup">
            <div class="mb-3">
              <label class="form-label">Full name</label>
              <input type="text" class="form-control" name="fullName" required>
            </div>
            <div class="mb-3">
              <label class="form-label">Email</label>
              <input type="email" class="form-control" name="email" required>
            </div>
            <div class="mb-3">
              <label class="form-label">Password</label>
              <input type="password" class="form-control" name="password" minlength="6" required>
            </div>
            <div class="mb-3">
              <label class="form-label">Role</label>
              <select class="form-select" name="role" id="roleSelect" required>
                <option value="STUDENT" selected>Student</option>
                <option value="FACULTY">Faculty</option>
                <option value="ADMIN">Admin</option>
              </select>
            </div>
            <div class="mb-3 student-field">
              <label class="form-label">Department</label>
              <input type="text" class="form-control" name="department">
            </div>
            <div class="mb-3 student-field">
              <label class="form-label">Semester</label>
              <input type="number" class="form-control" name="semester">
            </div>
            <div class="mb-3 faculty-field">
              <label class="form-label">Department</label>
              <input type="text" class="form-control" name="department">
            </div>
            <div class="mb-3 faculty-field">
              <label class="form-label">Designation</label>
              <input type="text" class="form-control" name="designation">
            </div>
            <button class="btn btn-primary w-100" type="submit">Sign up</button>
          </form>

          <div class="alert mt-3 d-none" id="msg"></div>

          <div class="text-center mt-3">
            <small>Already have an account? <a href="${pageContext.request.contextPath}/jsp/login.jsp">Log in</a></small>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
<script>
  const form = document.getElementById('signupForm');
  const msg = document.getElementById('msg');
  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    msg.classList.add('d-none');
    const formData = new FormData(form);
    const res = await fetch(form.action, { method: 'POST', body: formData });
    const data = await res.json().catch(()=>({}));
    if (res.ok && data && data.success) {
      msg.className = 'alert alert-success mt-3';
      msg.textContent = 'Account created. Redirecting to login...';
      setTimeout(()=>{ window.location.href='${pageContext.request.contextPath}/jsp/login.jsp'; }, 1000);
    } else {
      msg.className = 'alert alert-danger mt-3';
      msg.textContent = (data && data.error) ? ('Error: ' + data.error) : 'Failed to sign up.';
      msg.classList.remove('d-none');
    }
  });
</script>
</body>
</html>
