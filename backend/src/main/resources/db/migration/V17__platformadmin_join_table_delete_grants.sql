-- AdminUserRepositoryImpl and RoleRepositoryImpl save() by deleting and reinserting the
-- join-table rows for an aggregate's roles/permissions. V16 granted select/insert/update on
-- these tables but not delete, so that save() path failed with "permission denied".
grant delete on platformadmin.role_permission, platformadmin.admin_user_role to amansi_admin;
