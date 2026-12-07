-- =============================================================================
-- PharmaSys demo accounts (idempotent). Run in Supabase -> SQL Editor.
-- Creates/updates one login per role in auth.users + public.users.
-- Passwords are intentionally weak: DEMO USE ONLY. Delete these accounts
-- (or change passwords) before real staff use the system.
-- =============================================================================
create extension if not exists pgcrypto;

do $$
declare
  acct record;
  uid  uuid;
begin
  for acct in
    select * from (values
      ('admin@gmail.com',      'admin',      'Dr. Elena Reyes',        'Admin'),
      ('pharmacist@gmail.com', 'pharmacist', 'Marco Villanueva, RPh',  'Pharmacist'),
      ('cashier@gmail.com',    'cashier',    'Camille Santos',         'Cashier'),
      ('inventory@gmail.com',  'inventory',  'Rafael Mendoza',         'Inventory Staff'),
      ('manager@gmail.com',    'manager',    'Clarisse Navarro',       'Manager')
    ) as t(email, pw, full_name, role)
  loop
    select id into uid from auth.users where lower(email) = acct.email;

    if uid is null then
      uid := gen_random_uuid();
      insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password,
        email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
        created_at, updated_at,
        confirmation_token, recovery_token, email_change_token_new, email_change
      ) values (
        '00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated',
        acct.email, crypt(acct.pw, gen_salt('bf')),
        now(), '{"provider":"email","providers":["email"]}',
        jsonb_build_object('full_name', acct.full_name, 'role', acct.role),
        now(), now(),
        '', '', '', ''
      );

      insert into auth.identities (
        id, user_id, provider_id, identity_data, provider,
        last_sign_in_at, created_at, updated_at
      ) values (
        gen_random_uuid(), uid, uid::text,
        jsonb_build_object('sub', uid::text, 'email', acct.email, 'email_verified', true),
        'email', now(), now(), now()
      );
    else
      -- account already exists: reset its password and make sure it is confirmed
      update auth.users
         set encrypted_password = crypt(acct.pw, gen_salt('bf')),
             email_confirmed_at = coalesce(email_confirmed_at, now()),
             updated_at = now()
       where id = uid;
    end if;

    insert into public.users (user_id, full_name, email, role, status)
    values (uid, acct.full_name, acct.email, acct.role, 'Active')
    on conflict (user_id) do update
      set full_name = excluded.full_name,
          email     = excluded.email,
          role      = excluded.role,
          status    = 'Active',
          updated_at = now();
  end loop;
end $$;

-- Check the result
select u.email, u.role, u.status
from public.users u
where u.email in ('admin@gmail.com','pharmacist@gmail.com','cashier@gmail.com',
                  'inventory@gmail.com','manager@gmail.com')
order by u.role;
