let activityInterval = null;

function formatActivity(seconds) {
    const safeSeconds = Math.max(0, Number(seconds) || 0);
    const hours = Math.floor(safeSeconds / 3600);
    const mins = Math.floor((safeSeconds % 3600) / 60);
    const secs = safeSeconds % 60;
    const hh = String(hours).padStart(2, "0");
    const mm = String(mins).padStart(2, "0");
    const ss = String(secs).padStart(2, "0");
    return `${hh}:${mm}:${ss}`;
}

window.addEventListener('message', function(event) {
    const container = document.getElementById("scoreboard-container");

    if (event.data.action === "open") {
        document.getElementById("player-name").innerText = event.data.name;
        document.getElementById("player-id").innerText = event.data.id;
        document.getElementById("player-count").innerText = event.data.players + "/" + event.data.maxPlayers;
        
        let activityRemaining = Math.max(0, Number(event.data.activityRemaining) || 0);
        const activityEl = document.getElementById("activity-reward");
        activityEl.innerText = formatActivity(activityRemaining);
        
        if (activityInterval) {
            clearInterval(activityInterval);
            activityInterval = null;
        }
        
        activityInterval = setInterval(() => {
            if (activityRemaining > 0) {
                activityRemaining -= 1;
            }
            activityEl.innerText = formatActivity(activityRemaining);
        }, 1000);
        
        document.getElementById("player-avatar").src = event.data.avatar;

        let jobText = event.data.job;
        let jobParts = jobText.split(' - ');
        if (jobParts.length === 2 && jobParts[0] === jobParts[1]) {
            jobText = jobParts[0];
        }
        document.getElementById("player-job").innerText = jobText;

        const staffList = document.getElementById("staff-list");
        staffList.innerHTML = "";

        if (event.data.staff.length > 0) {
            event.data.staff.forEach(s => {
                let div = document.createElement("div");
                div.className = "staff-item";
                
                div.innerHTML = `
                    <div class="staff-info">
                        <img src="${s.avatar}" class="staff-img">
                        <div class="staff-name">${s.name}</div>
                    </div>
                `;
                staffList.appendChild(div);
            });
        } else {
            staffList.innerHTML = `<div style="text-align:center; font-size: 10px; color:#666; padding: 10px;">NO STAFF ONLINE</div>`;
        }

        container.classList.add("show");

    } else if (event.data.action === "close") {
        if (activityInterval) {
            clearInterval(activityInterval);
            activityInterval = null;
        }
        container.classList.remove("show");
    }
});
