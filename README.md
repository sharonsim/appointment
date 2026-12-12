# Appointment Reminder

A mobile-first appointment reminder web app designed for older adults.

Live: https://sharonsim.github.io/appointment/

- The next upcoming appointment is shown prominently at the top.
- Later appointments are listed as simple cards, sorted by date and time.
- A large **Add Appointment** button opens a simple form: name, date, time, location and a short note.
- Each card has a **Delete** button that asks "Yes, delete it" or "No, keep it" first.
- Large text, high contrast, large touch targets and simple icons.

## Same list on several phones

Appointments are saved online (Supabase), so the same list shows on every device that uses the same list code.
The first device makes a 12-character list code. At the bottom of the page, **Use this list on another phone**
shows a link and the code. Open the link, or type the code, on the other phone.

There is no login: anyone with the code can see and change that list, so share it only with family.

## Setup (for a new copy)

1. Create a free Supabase project.
2. Run `supabase-setup.sql` in the Supabase SQL Editor.
3. Put the project URL and the **publishable** (public) key at the top of the script in `index.html`.
   Never put the secret or service_role key in this file.

The table is closed to the public. The page can only use three functions, and each needs the list code.
