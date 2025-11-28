import React from 'react';

function Dashboard({ user, setUser }) {
  const courses = [
    { id: 1, title: 'Introduction to React', instructor: 'John Doe', progress: 60 },
    { id: 2, title: 'Java Spring Boot Mastery', instructor: 'Jane Smith', progress: 30 },
    { id: 3, title: 'Database Design with MySQL', instructor: 'Bob Wilson', progress: 0 },
  ];

  const handleLogout = () => {
    setUser(null);
  };

  return (
    <div className="dashboard">
      <div className="header">
        <h1>Welcome, {user.username}!</h1>
        <button onClick={handleLogout} style={{width: 'auto', backgroundColor: '#dc3545'}}>Logout</button>
      </div>
      
      <h2>Your Courses</h2>
      <div className="course-grid">
        {courses.map(course => (
          <div key={course.id} className="course-card">
            <h3>{course.title}</h3>
            <p>Instructor: {course.instructor}</p>
            <div style={{marginTop: '1rem'}}>
              <div style={{display: 'flex', justifyContent: 'space-between', marginBottom: '0.5rem'}}>
                <span>Progress</span>
                <span>{course.progress}%</span>
              </div>
              <div style={{width: '100%', height: '8px', background: '#eee', borderRadius: '4px'}}>
                <div style={{
                  width: `${course.progress}%`, 
                  height: '100%', 
                  background: '#28a745', 
                  borderRadius: '4px'
                }}></div>
              </div>
            </div>
            <button style={{marginTop: '1rem'}}>Continue Learning</button>
          </div>
        ))}
      </div>
    </div>
  );
}

export default Dashboard;
