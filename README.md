# GORSKI VUCI UB – Training Manager

Početni web-app paket za klupski sistem, na srpskom jeziku.

## Šta je uključeno
- Prijava korisnika preko Supabase Auth.
- Uloge `admin` (trener) i `athlete` (takmičar).
- Pregled i kreiranje rasporeda treninga.
- Lični dnevnik treninga.
- Osnovne tabele za članove, prisustvo i sportska merenja.
- Row Level Security pravila za ograničavanje pristupa podacima.

## Važno
Ovo je početni razvojni paket, nije već objavljena internet aplikacija. Za rad sa stvarnim nalozima potrebni su Supabase projekat, podešena baza i objavljivanje sajta.

## Podešavanje baze
1. Otvoriti https://supabase.com/ i napraviti projekat.
2. U projektu otvoriti SQL Editor.
3. Kopirati sadržaj `schema.sql` i pokrenuti ga.
4. U Authentication podesiti pozivanje korisnika (Invite user) i isključiti javnu registraciju.
5. U Authentication > Users pozvati svoj e-mail kao prvog korisnika.
6. Kopirati njegov User UID.
7. U SQL Editor-u izvršiti poslednji INSERT iz `schema.sql`, zamenjujući UUID i ime. Uloga mora biti `admin`.
8. U Project Settings > API kopirati Project URL i anon/public key.

## Pokretanje aplikacije
Najjednostavnije je postaviti `index.html` i `manifest.webmanifest` na statički hosting (npr. Netlify ili Vercel).
Supabase Project URL i javni publishable ključ su unapred podešeni u `index.html`. Članovi otvaraju objavljenu adresu i prijavljuju se svojim e-mailom i lozinkom; ne unose Project URL niti API ključ.

## Pozivanje takmičara
1. U Supabase Dashboard > Authentication > Users izabrati Invite user.
2. Pozvati e-mail takmičara.
3. Nakon što se korisnik pojavi u Auth Users, kopirati njegov User UID.
4. U SQL Editor-u dodati profil:
   `insert into public.profiles (id, full_name, role) values ('UUID', 'Ime Prezime', 'athlete');`

## Bezbednost
- Nikada ne stavljati `service_role` ključ u browser ili u ovaj projekat.
- Koristiti samo anon/public ključ u klijentskoj aplikaciji.
- RLS pravila u `schema.sql` su obavezna.
- Za produkciju dodati potvrdu e-maila, backup baze i proveru podešavanja pozivnih linkova.
- Prvi admin se dodeljuje ručno jer ne postoji javna registracija.

## Ograničenja ove početne verzije
Administratorski ekran trenutno prikazuje članove i omogućava unos treninga. Evidencija prisustva, individualni programi po vežbama, grafikoni, izveštaji i kompletno upravljanje pozivima predviđeni su za narednu iteraciju.
