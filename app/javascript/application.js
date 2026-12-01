// Configure your import map in config/importmap.rb.
import "@hotwired/turbo-rails"
import "controllers"

// ScribePass responsive mobile navigation
document.addEventListener("click", (event) => {
  const toggle = event.target.closest(".mobile-menu-toggle");

  if (toggle) {
    const navbar = toggle.closest(".navbar");

    if (!navbar) return;

    const isOpen = navbar.classList.toggle("mobile-menu-open");
    toggle.setAttribute("aria-expanded", isOpen);
    return;
  }

  // Close the mobile menu after a navigation link is selected.
  const navLink = event.target.closest(".navbar-menu a");

  if (navLink) {
    const navbar = navLink.closest(".navbar") ||
                   document.querySelector(".navbar");

    if (navbar) {
      navbar.classList.remove("mobile-menu-open");

      const menuButton = navbar.querySelector(".mobile-menu-toggle");

      if (menuButton) {
        menuButton.setAttribute("aria-expanded", "false");
      }
    }
  }
});