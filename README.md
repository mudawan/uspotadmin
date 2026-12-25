# Al Rehman School, Talagang: Wi-Fi portal UI

Goal: improve the look and usability. Do not change behaviour.
Folder paths mirror the router (Linksys MX4200, OpenWrt 25.12.6, uspot).

## Pages
| File | Page | Served at |
|---|---|---|
| credentials.ut | Sign in | http://192.168.20.1/hotspot |
| connected.ut | Connected, sign out | same |
| logoff.ut | Signed out | same |
| header.html, footer.html | Shared frame and CSS for the pages above and mypassword | |
| mypassword | Self-service password change | https://192.168.20.1:8443/cgi-bin/mypassword |
| portal-admin | Manager login, users, tickets | https://192.168.20.1:8443/cgi-bin/portal-admin |
| lib.uc | page() holds the admin page CSS and frame. The rest is logic | |

## Rules
- No external fonts, CDNs or images: users have no internet before sign-in.
- Keep it small (router flash). Captive portal mini browsers are limited, so sign-in must work without JavaScript.
- Keep every form's action, method, input names, button name/value pairs and hidden fields.
- .ut files are ucode templates: keep the Status/Content-Type lines, the blank line after them, include(header/footer), and {{ }} / {% %} code.
- header.html and footer.html are also processed as templates: avoid {{, {% and {# in CSS or JS.
- portal-admin, mypassword and lib.uc are ucode programs: change markup and CSS only. Keep esc() around displayed values, and keep login, session, token and validation code unchanged.
- Keep LF line endings. CGI files stay executable (chmod 755).
- Urdu text, if added, needs UTF-8 and dir="rtl".

## Return
The same folder layout with changed files only, and a short list of changes.
Do not include passwords or router backups.
