function togglePassword(inputId, button) {

    const input = document.getElementById(inputId);

    const isHidden = input.type === "password";

    input.type = isHidden ? "text" : "password";

    button.textContent = isHidden ? "Ẩn" : "Hiện";

    button.setAttribute(
        "aria-pressed",
        String(isHidden)
    );
}