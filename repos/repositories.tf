locals {
  repositories = {
    infrastructure = { description = "Terraform configuration for my personal infrastructure (GitHub).", merge_method = "squash" }
    homelab        = { description = "Ansible playbooks for my self-hosted services.", merge_method = "squash" }
    dotfiles       = { description = "Nix configurations for my machines (NixOS, Darwin, WSL).", merge_method = "squash" }

    portfolio = {
      description            = "My personal portfolio website."
      homepage_url           = "https://eugen.codes"
      merge_method           = "squash"
      required_status_checks = ["Validate"]
    }

    deepswe-enhanced = {
      description            = "Combines the DeepSWE leaderboard with OpenRouter throughput data and SemiAnalysis subscription research to compare models by effective cost, speed, and bang for buck."
      homepage_url           = "https://deepswe.eugen.codes"
      merge_method           = "squash"
      required_status_checks = ["Validate"]
    }

    aptabase-rs = {
      description            = "Rust SDK for Aptabase: Open Source, Privacy-First and Simple Analytics for Mobile, Desktop and Web Apps"
      homepage_url           = "https://crates.io/crates/aptabase-rs"
      merge_method           = "squash"
      required_status_checks = ["Check", "Check example"]
    }

    git-vmr = {
      description            = "Git CLI wrapper for interacting with multiple repositories as a single unified workspace."
      homepage_url           = "https://eugencowie.github.io/git-vmr"
      merge_method           = "squash"
      required_status_checks = ["Check (macos-latest)", "Check (ubuntu-latest)", "Check (windows-latest)"]
    }

    oranda = {
      description            = "🎁 generate beautiful landing pages for your developer tools"
      homepage_url           = "https://axodotdev.github.io/oranda"
      merge_method           = "squash"
      required_status_checks = ["fmt", "clippy", "docs", "test (ubuntu-latest)", "test (windows-latest)", "test (macos-latest)", "plan"]
    }
  }

  merge_methods = { for name, repo in local.repositories : name => try(repo.merge_method, "merge") }
}

resource "github_repository" "this" {
  for_each = local.repositories

  name         = each.key
  description  = each.value.description
  homepage_url = try(each.value.homepage_url, null)
  visibility   = "public"

  # Fallback: archive rather than delete if this whole block, and its destroy = false, is removed
  archive_on_destroy = true

  has_issues   = true
  has_wiki     = true
  has_projects = false

  allow_merge_commit     = local.merge_methods[each.key] == "merge"
  allow_rebase_merge     = false
  allow_squash_merge     = local.merge_methods[each.key] == "squash"
  allow_auto_merge       = true
  delete_branch_on_merge = true

  squash_merge_commit_title   = local.merge_methods[each.key] == "squash" ? "PR_TITLE" : null
  squash_merge_commit_message = local.merge_methods[each.key] == "squash" ? "COMMIT_MESSAGES" : null

  # Removing a repository from local.repositories only stops managing it
  lifecycle {
    destroy = false
  }
}
